#include "default.h"

#include <windows.h>
#include <shellapi.h>
#include <shlobj.h>
#include <shlwapi.h>
#include <wrl/client.h>

namespace {

// A test compares these with lib/formats.dart.
constexpr const wchar_t* kVideo[] = {
    L".3g2", L".3gp", L".amv", L".asf", L".avi", L".bik", L".divx", L".drc", L".dv", L".evo",
    L".f4v", L".flv", L".gxf", L".h264", L".hevc", L".ivf", L".m1v", L".m2t", L".m2ts", L".m2v",
    L".m4v", L".mkv", L".mov", L".mp2v", L".mp4", L".mpe", L".mpeg", L".mpg", L".mpv", L".mts",
    L".mxf", L".nsv", L".nut", L".ogm", L".ogv", L".ps", L".qt", L".rm", L".rmvb", L".smk", L".tod",
    L".tp", L".trp", L".ts", L".vob", L".vro", L".webm", L".wmv", L".wtv", L".y4m",
};
constexpr const wchar_t* kAudio[] = {
    L".8svx", L".aa3", L".aac", L".ac3", L".adts", L".aif", L".aifc", L".aiff", L".alac", L".amr",
    L".ape", L".at3", L".au", L".awb", L".caf", L".dff", L".dsf", L".dts", L".dtshd", L".eac3",
    L".ec3", L".flac", L".gsm", L".iff", L".m4a", L".m4b", L".m4r", L".mka", L".mlp", L".mp1",
    L".mp2", L".mp3", L".mpa", L".mpc", L".mpga", L".oga", L".ogg", L".oma", L".omg", L".opus",
    L".ra", L".ram", L".shn", L".snd", L".spx", L".tak", L".thd", L".tta", L".voc", L".vqf",
    L".w64", L".wav", L".weba", L".wma", L".wv", L".xa", L".m3u", L".m3u8", L".pls",
};

constexpr wchar_t kVideoId[] = L"IngUnMedia.Video", kAudioId[] = L"IngUnMedia.Audio";
constexpr wchar_t kName[] = L"IngUn Media";
constexpr wchar_t kOwn[] = L"Software\\IngUn Media";

bool Write(HKEY root, const std::wstring& key, const wchar_t* name, const std::wstring& value) {
  return RegSetKeyValueW(root, key.c_str(), name, REG_SZ, value.c_str(),
                         static_cast<DWORD>((value.size() + 1) * sizeof(wchar_t))) == ERROR_SUCCESS;
}

bool Has(HKEY root) {
  return RegGetValueW(root, L"Software\\RegisteredApplications", kName, RRF_RT_REG_SZ, nullptr, nullptr, nullptr) == ERROR_SUCCESS;
}

std::wstring Exe() {
  std::wstring s(32768, 0);
  s.resize(GetModuleFileNameW(nullptr, s.data(), static_cast<DWORD>(s.size())));
  return s;
}

BOOL CALLBACK FindTaker(HWND h, LPARAM out) {
  if (!GetPropW(h, kTakesPaths)) return TRUE;
  *reinterpret_cast<HWND*>(out) = h;
  return FALSE;
}

}  // namespace

bool RegisterFileTypes(bool everyone) {
  const HKEY root = everyone ? HKEY_LOCAL_MACHINE : HKEY_CURRENT_USER;
  const std::wstring exe = Exe(), command = L"\"" + exe + L"\" \"%1\"", icon = L"\"" + exe + L"\",0";
  const std::wstring classes = L"Software\\Classes\\", can = std::wstring(kOwn) + L"\\Capabilities";
  bool ok = true;
  for (const wchar_t* id : {kVideoId, kAudioId}) {
    const std::wstring key = classes + id;
    ok = ok && Write(root, key, nullptr, id == kVideoId ? L"Video" : L"Audio") && Write(root, key + L"\\DefaultIcon", nullptr, icon) &&
         Write(root, key + L"\\shell\\open", L"MultiSelectModel", L"Player") && Write(root, key + L"\\shell\\open\\command", nullptr, command);
  }
  const auto type = [&](const wchar_t* ext, const wchar_t* id) {
    // Only offered next to what is there: the choice stays the person's.
    ok = ok && Write(root, classes + ext + L"\\OpenWithProgids", id, L"") && Write(root, can + L"\\FileAssociations", ext, id);
  };
  for (const wchar_t* e : kVideo) type(e, kVideoId);
  for (const wchar_t* e : kAudio) type(e, kAudioId);
  ok = ok && Write(root, can, L"ApplicationName", kName) &&
       Write(root, can, L"ApplicationDescription", L"Plays every video and sound file, with a professional equalizer.") &&
       Write(root, can, L"ApplicationIcon", icon) && Write(root, L"Software\\RegisteredApplications", kName, can);
  SHChangeNotify(SHCNE_ASSOCCHANGED, SHCNF_IDLIST, nullptr, nullptr);
  return ok;
}

void UnregisterFileTypes(bool everyone) {
  const HKEY root = everyone ? HKEY_LOCAL_MACHINE : HKEY_CURRENT_USER;
  const std::wstring classes = L"Software\\Classes\\";
  const auto forget = [&](const wchar_t* ext, const wchar_t* id) {
    const std::wstring key = classes + ext + L"\\OpenWithProgids";
    RegDeleteKeyValueW(root, key.c_str(), id);
    SHDeleteEmptyKeyW(root, key.c_str());
    SHDeleteEmptyKeyW(root, (classes + ext).c_str());
  };
  for (const wchar_t* e : kVideo) forget(e, kVideoId);
  for (const wchar_t* e : kAudio) forget(e, kAudioId);
  SHDeleteKeyW(root, (classes + kVideoId).c_str());
  SHDeleteKeyW(root, (classes + kAudioId).c_str());
  RegDeleteKeyValueW(root, L"Software\\RegisteredApplications", kName);
  SHDeleteKeyW(root, kOwn);
  SHChangeNotify(SHCNE_ASSOCCHANGED, SHCNF_IDLIST, nullptr, nullptr);
}

bool IsDefaultFor(const std::string& kind) {
  const bool video = kind == "video";
  for (const wchar_t* ext : video ? std::initializer_list<const wchar_t*>{L".mp4", L".mkv"} : std::initializer_list<const wchar_t*>{L".mp3", L".flac"}) {
    wchar_t id[256];
    DWORD n = 256;
    if (FAILED(AssocQueryStringW(ASSOCF_NONE, ASSOCSTR_PROGID, ext, nullptr, id, &n)) || wcscmp(id, video ? kVideoId : kAudioId) != 0) return false;
  }
  return true;
}

bool OpenDefaultSettings() {
  const bool machine = Has(HKEY_LOCAL_MACHINE);
  if (!machine && !Has(HKEY_CURRENT_USER) && !RegisterFileTypes(false)) return false;
  // Windows 11 goes straight to this program; Windows 10 opens the list.
  const wchar_t* page = machine ? L"ms-settings:defaultapps?registeredAppMachine=IngUn%20Media" : L"ms-settings:defaultapps?registeredAppUser=IngUn%20Media";
  return reinterpret_cast<INT_PTR>(ShellExecuteW(nullptr, L"open", page, nullptr, nullptr, SW_SHOWNORMAL)) > 32;
}

bool HandToOpenWindow(const std::string& paths) {
  HWND h = nullptr;
  EnumWindows(FindTaker, reinterpret_cast<LPARAM>(&h));
  if (!h) return false;
  DWORD pid = 0;
  GetWindowThreadProcessId(h, &pid);
  AllowSetForegroundWindow(pid);
  COPYDATASTRUCT data = {kOpenPath, static_cast<DWORD>(paths.size()), const_cast<char*>(paths.data())};
  DWORD_PTR taken = 0;
  return SendMessageTimeoutW(h, WM_COPYDATA, 0, reinterpret_cast<LPARAM>(&data), SMTO_ABORTIFHUNG, 3000, &taken) && taken;
}
