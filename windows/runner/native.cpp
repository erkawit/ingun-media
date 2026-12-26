#include "native.h"

#include <dwmapi.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include <objidl.h>
#include <shellapi.h>
#include <shlobj.h>
#include <shobjidl.h>
#include <windowsx.h>
#include <wrl/client.h>

#include <algorithm>
#include <atomic>
#include <memory>
#include <string>
#include <vector>

#include "default.h"
#include "media.h"

using flutter::EncodableList;
using flutter::EncodableMap;
using flutter::EncodableValue;
using Microsoft::WRL::ComPtr;
using Channel = flutter::MethodChannel<EncodableValue>;
using Result = flutter::MethodResult<EncodableValue>;

namespace {

std::unique_ptr<Channel> g_channel;
HWND g_window = nullptr;
HWND g_view = nullptr;
bool g_frameless = false;

// Files that came before the app listened.
EncodableList g_early;
bool g_ready = false;

constexpr UINT kButton = WM_APP + 71;
constexpr UINT_PTR kSubclass = 71;

std::wstring Wide(const std::string& s) {
  if (s.empty()) return L"";
  int n = MultiByteToWideChar(CP_UTF8, 0, s.data(), static_cast<int>(s.size()), nullptr, 0);
  std::wstring w(n, 0);
  MultiByteToWideChar(CP_UTF8, 0, s.data(), static_cast<int>(s.size()), w.data(), n);
  return w;
}

std::string Narrow(const std::wstring& w) {
  if (w.empty()) return "";
  int n = WideCharToMultiByte(CP_UTF8, 0, w.data(), static_cast<int>(w.size()), nullptr, 0, nullptr, nullptr);
  std::string s(n, 0);
  WideCharToMultiByte(CP_UTF8, 0, w.data(), static_cast<int>(w.size()), s.data(), n, nullptr, nullptr);
  return s;
}

const EncodableValue* Find(const EncodableMap& m, const char* key) {
  auto it = m.find(EncodableValue(key));
  return it == m.end() ? nullptr : &it->second;
}

std::string Text(const EncodableMap& m, const char* key) {
  const auto* v = Find(m, key);
  const auto* s = v ? std::get_if<std::string>(v) : nullptr;
  return s ? *s : "";
}

bool Flag(const EncodableMap& m, const char* key) {
  const auto* v = Find(m, key);
  const auto* b = v ? std::get_if<bool>(v) : nullptr;
  return b && *b;
}

double Real(const EncodableMap& m, const char* key) {
  const auto* v = Find(m, key);
  const auto* d = v ? std::get_if<double>(v) : nullptr;
  return d ? *d : 0;
}

void Tell(const char* what, EncodableMap a = {}) {
  if (g_channel) g_channel->InvokeMethod(what, std::make_unique<EncodableValue>(std::move(a)));
}

EncodableList FromDrop(HDROP drop) {
  EncodableList out;
  UINT n = DragQueryFileW(drop, 0xFFFFFFFF, nullptr, 0);
  for (UINT i = 0; i < n; i++) {
    std::wstring s(DragQueryFileW(drop, i, nullptr, 0) + 1, 0);
    DragQueryFileW(drop, i, s.data(), static_cast<UINT>(s.size()));
    s.pop_back();
    out.push_back(EncodableValue(Narrow(s)));
  }
  return out;
}

// ---- dropping files onto the window

class DropTarget : public IDropTarget {
 public:
  ULONG STDMETHODCALLTYPE AddRef() override { return ++refs_; }
  ULONG STDMETHODCALLTYPE Release() override {
    ULONG n = --refs_;
    if (n == 0) delete this;
    return n;
  }
  HRESULT STDMETHODCALLTYPE QueryInterface(REFIID id, void** out) override {
    if (id == IID_IUnknown || id == IID_IDropTarget) {
      *out = static_cast<IDropTarget*>(this);
      AddRef();
      return S_OK;
    }
    *out = nullptr;
    return E_NOINTERFACE;
  }
  HRESULT STDMETHODCALLTYPE DragEnter(IDataObject* data, DWORD keys, POINTL pt, DWORD* effect) override {
    FORMATETC f = {CF_HDROP, nullptr, DVASPECT_CONTENT, -1, TYMED_HGLOBAL};
    ok_ = data->QueryGetData(&f) == S_OK;
    return DragOver(keys, pt, effect);
  }
  HRESULT STDMETHODCALLTYPE DragOver(DWORD keys, POINTL pt, DWORD* effect) override {
    *effect = Choose(keys, *effect);
    if (ok_ && !told_) Tell("dragOver");
    told_ = ok_;
    return S_OK;
  }
  HRESULT STDMETHODCALLTYPE DragLeave() override {
    if (ok_) Tell("dragLeave");
    told_ = false;
    return S_OK;
  }
  HRESULT STDMETHODCALLTYPE Drop(IDataObject* data, DWORD keys, POINTL pt, DWORD* effect) override {
    if (!ok_) {
      *effect = DROPEFFECT_NONE;
      return S_OK;
    }
    FORMATETC f = {CF_HDROP, nullptr, DVASPECT_CONTENT, -1, TYMED_HGLOBAL};
    STGMEDIUM m = {};
    if (SUCCEEDED(data->GetData(&f, &m))) {
      EncodableList list = FromDrop(static_cast<HDROP>(m.hGlobal));
      ReleaseStgMedium(&m);
      told_ = false;
      Tell("dragDrop", {{EncodableValue("paths"), EncodableValue(list)}});
    }
    // Never "move": the files stay where they are.
    *effect = DROPEFFECT_COPY;
    return S_OK;
  }

 private:
  DWORD Choose(DWORD, DWORD allowed) const {
    if (!ok_) return DROPEFFECT_NONE;
    return allowed & DROPEFFECT_COPY ? DROPEFFECT_COPY : (allowed & DROPEFFECT_LINK);
  }
  std::atomic<ULONG> refs_{1};
  bool ok_ = false, told_ = false;
};

// ---- windows

// The installer's window: fixed size, centered, and drawn by Flutter up to the
// edge. The caption style stays, for the system's shadow and round corners.
void SetupWindow(int width, int height) {
  g_frameless = true;
  SetWindowLongPtr(g_window, GWL_STYLE,
                   GetWindowLongPtr(g_window, GWL_STYLE) & ~static_cast<LONG_PTR>(WS_THICKFRAME | WS_MAXIMIZEBOX));
  MONITORINFO mi{sizeof(mi)};
  GetMonitorInfo(MonitorFromWindow(g_window, MONITOR_DEFAULTTONEAREST), &mi);
  const int dpi = static_cast<int>(GetDpiForWindow(g_window));
  const int dw = mi.rcWork.right - mi.rcWork.left, dh = mi.rcWork.bottom - mi.rcWork.top;
  const int w = std::min(MulDiv(width, dpi, 96), dw), h = std::min(MulDiv(height, dpi, 96), dh);
  const int round = 2;  // DWMWCP_ROUND, on Windows 11
  DwmSetWindowAttribute(g_window, 33 /* DWMWA_WINDOW_CORNER_PREFERENCE */, &round, sizeof(round));
  const MARGINS edge{0, 0, 0, 1};
  DwmExtendFrameIntoClientArea(g_window, &edge);
  SetWindowPos(g_window, nullptr, mi.rcWork.left + (dw - w) / 2, mi.rcWork.top + (dh - h) / 2, w, h,
               SWP_FRAMECHANGED | SWP_NOZORDER | SWP_NOACTIVATE);
}

// Covers the screen, taskbar included, and goes back to where it was.
void FullScreen(bool on) {
  static WINDOWPLACEMENT before{sizeof(before)};
  static LONG_PTR style = 0;
  if (on == (style != 0)) return;
  if (on) {
    GetWindowPlacement(g_window, &before);
    style = GetWindowLongPtr(g_window, GWL_STYLE);
    MONITORINFO mi{sizeof(mi)};
    GetMonitorInfo(MonitorFromWindow(g_window, MONITOR_DEFAULTTONEAREST), &mi);
    SetWindowLongPtr(g_window, GWL_STYLE, style & ~static_cast<LONG_PTR>(WS_OVERLAPPEDWINDOW));
    SetWindowPos(g_window, nullptr, mi.rcMonitor.left, mi.rcMonitor.top, mi.rcMonitor.right - mi.rcMonitor.left,
                 mi.rcMonitor.bottom - mi.rcMonitor.top, SWP_NOZORDER | SWP_FRAMECHANGED);
  } else {
    SetWindowLongPtr(g_window, GWL_STYLE, style);
    style = 0;
    SetWindowPlacement(g_window, &before);
    SetWindowPos(g_window, nullptr, 0, 0, 0, 0, SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER | SWP_FRAMECHANGED);
  }
}

std::string PathOf(IShellItem* item) {
  PWSTR path = nullptr;
  if (FAILED(item->GetDisplayName(SIGDN_FILESYSPATH, &path))) return "";
  std::string out = Narrow(path);
  CoTaskMemFree(path);
  return out;
}

// Asks for files, or for a folder when `types` is null.
EncodableList Pick(const EncodableList* types, bool many) {
  EncodableList out;
  ComPtr<IFileOpenDialog> dialog;
  if (FAILED(CoCreateInstance(CLSID_FileOpenDialog, nullptr, CLSCTX_INPROC_SERVER, IID_PPV_ARGS(&dialog)))) return out;
  DWORD options = 0;
  dialog->GetOptions(&options);
  dialog->SetOptions(options | FOS_FORCEFILESYSTEM | (types ? FOS_FILEMUSTEXIST : FOS_PICKFOLDERS) | (many ? FOS_ALLOWMULTISELECT : 0));
  std::wstring pattern;
  if (types) {
    for (const auto& t : *types) {
      if (const auto* s = std::get_if<std::string>(&t)) pattern += (pattern.empty() ? L"*." : L";*.") + Wide(*s);
    }
    const COMDLG_FILTERSPEC specs[] = {{L"IngUn Media", pattern.c_str()}, {L"*.*", L"*.*"}};
    dialog->SetFileTypes(2, specs);
  }
  ComPtr<IShellItemArray> items;
  DWORD n = 0;
  if (FAILED(dialog->Show(g_window)) || FAILED(dialog->GetResults(&items)) || FAILED(items->GetCount(&n))) return out;
  for (DWORD i = 0; i < n; i++) {
    ComPtr<IShellItem> item;
    if (SUCCEEDED(items->GetItemAt(i, &item))) {
      std::string p = PathOf(item.Get());
      if (!p.empty()) out.push_back(EncodableValue(p));
    }
  }
  return out;
}

std::string SaveAs(const std::wstring& name) {
  ComPtr<IFileSaveDialog> dialog;
  if (FAILED(CoCreateInstance(CLSID_FileSaveDialog, nullptr, CLSCTX_INPROC_SERVER, IID_PPV_ARGS(&dialog)))) return "";
  const std::wstring ext = name.substr(name.rfind(L'.') + 1), pattern = L"*." + ext;
  const COMDLG_FILTERSPEC spec[] = {{ext.c_str(), pattern.c_str()}};
  dialog->SetFileTypes(1, spec);
  dialog->SetDefaultExtension(ext.c_str());
  dialog->SetFileName(name.c_str());
  ComPtr<IShellItem> item;
  if (FAILED(dialog->Show(g_window)) || FAILED(dialog->GetResult(&item))) return "";
  return PathOf(item.Get());
}

void Reveal(const std::wstring& path) {
  PIDLIST_ABSOLUTE id = nullptr;
  if (FAILED(SHParseDisplayName(path.c_str(), nullptr, &id, 0, nullptr))) return;
  SHOpenFolderAndSelectItems(id, 0, nullptr, 0);
  CoTaskMemFree(id);
}

constexpr const char* kButtons[] = {"play", "pause", "stop", "next", "previous", "seek"};

LRESULT CALLBACK ViewProc(HWND h, UINT msg, WPARAM w, LPARAM l, UINT_PTR, DWORD_PTR) {
  if (msg == kButton && w < std::size(kButtons)) {
    Tell("button", {{EncodableValue("name"), EncodableValue(kButtons[w])}, {EncodableValue("at"), EncodableValue(static_cast<double>(l) / 1000)}});
    return 0;
  }
  return DefSubclassProc(h, msg, w, l);
}

void HandleCall(const flutter::MethodCall<EncodableValue>& call, std::unique_ptr<Result> result) {
  static const EncodableMap kNone;
  const auto* args = call.arguments() ? std::get_if<EncodableMap>(call.arguments()) : nullptr;
  const EncodableMap& a = args ? *args : kNone;
  const std::string& name = call.method_name();

  if (name == "ready") {
    g_ready = true;
    result->Success(EncodableValue(g_early));
    g_early.clear();
  } else if (name == "titleBar") {
    BOOL dark = Flag(a, "dark");
    DwmSetWindowAttribute(g_window, 20 /* DWMWA_USE_IMMERSIVE_DARK_MODE */, &dark, sizeof(dark));
    result->Success();
  } else if (name == "title") {
    const std::wstring t = Wide(Text(a, "text"));
    SetWindowTextW(g_window, t.empty() ? L"IngUn Media" : (t + L" \x2013 IngUn Media").c_str());
    result->Success();
  } else if (name == "pickFiles") {
    const auto* v = Find(a, "ext");
    const auto* types = v ? std::get_if<EncodableList>(v) : nullptr;
    static const EncodableList none;
    result->Success(EncodableValue(Pick(types ? types : &none, Flag(a, "many"))));
  } else if (name == "pickFolder") {
    const EncodableList l = Pick(nullptr, false);
    result->Success(l.empty() ? EncodableValue() : l.front());
  } else if (name == "saveAs") {
    const std::string p = SaveAs(Wide(Text(a, "name")));
    result->Success(p.empty() ? EncodableValue() : EncodableValue(p));
  } else if (name == "fullscreen") {
    FullScreen(Flag(a, "on"));
    result->Success();
  } else if (name == "onTop") {
    SetWindowPos(g_window, Flag(a, "on") ? HWND_TOPMOST : HWND_NOTOPMOST, 0, 0, 0, 0, SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE);
    result->Success();
  } else if (name == "reveal") {
    Reveal(Wide(Text(a, "path")));
    result->Success();
  } else if (name == "openUrl") {
    // Web pages only: this function would start programs as well.
    const std::string u = Text(a, "url");
    if (u.rfind("https://", 0) == 0) ShellExecuteW(g_window, L"open", Wide(u).c_str(), nullptr, nullptr, SW_SHOWNORMAL);
    result->Success();
  } else if (name == "nowPlaying") {
    if (!args) {
      MediaClear();
    } else {
      MediaShow({Wide(Text(a, "title")), Wide(Text(a, "artist")), Wide(Text(a, "album")), Flag(a, "playing"), Flag(a, "video"), Real(a, "position"),
                 Real(a, "duration"), Real(a, "speed")});
    }
    result->Success();
  } else if (name == "isDefault") {
    result->Success(EncodableValue(IsDefaultFor(Text(a, "kind"))));
  } else if (name == "makeDefault") {
    result->Success(EncodableValue(OpenDefaultSettings()));
  } else if (name == "setupWindow") {
    SetupWindow(static_cast<int>(Real(a, "width")), static_cast<int>(Real(a, "height")));
    result->Success();
  } else if (name == "dragWindow") {
    // Answer first: moving blocks until the mouse button is released.
    result->Success();
    ReleaseCapture();
    SendMessage(g_window, WM_NCLBUTTONDOWN, HTCAPTION, 0);
  } else if (name == "minimizeWindow") {
    ShowWindow(g_window, SW_MINIMIZE);
    result->Success();
  } else {
    result->NotImplemented();
  }
}

}  // namespace

bool FramelessWindow() { return g_frameless; }

void OpenPaths(const std::string& paths) {
  EncodableList list;
  for (size_t at = 0; at < paths.size();) {
    size_t end = paths.find('\n', at);
    if (end == std::string::npos) end = paths.size();
    if (end > at) list.push_back(EncodableValue(paths.substr(at, end - at)));
    at = end + 1;
  }
  if (list.empty()) return;
  if (g_ready) {
    Tell("openPaths", {{EncodableValue("paths"), EncodableValue(list)}});
  } else {
    g_early.insert(g_early.end(), list.begin(), list.end());
  }
}

void RegisterNative(flutter::FlutterEngine* engine, HWND window, HWND view) {
  g_window = window;
  g_view = view;
  g_channel = std::make_unique<Channel>(engine->messenger(), "ingun/native", &flutter::StandardMethodCodec::GetInstance());
  g_channel->SetMethodCallHandler([](const auto& call, auto result) { HandleCall(call, std::move(result)); });
  SetWindowSubclass(view, ViewProc, kSubclass, 0);
  auto* target = new DropTarget();
  RegisterDragDrop(view, target);
  target->Release();
  MediaStart(window, [view](const char* name, double at) {
    for (WPARAM i = 0; i < std::size(kButtons); i++) {
      if (strcmp(name, kButtons[i]) == 0) PostMessage(view, kButton, i, static_cast<LPARAM>(at * 1000));
    }
  });
}

void UnregisterNative(HWND view) {
  MediaStop();
  RevokeDragDrop(view);
  RemoveWindowSubclass(view, ViewProc, kSubclass);
  g_channel = nullptr;
}
