/// All texts of the app: a key, then English, Thai, Chinese, Japanese, Korean,
/// Vietnamese, Indonesian, German, French, Spanish, Portuguese and Russian.
/// A line with one text only is the same in every language.
const table = r'''
# Places
nowPlaying | Player | เล่น | 播放 | 再生 | 재생 | Trình phát | Pemutar | Player | Lecteur | Reproductor | Player | Плеер
library | Library | คลังสื่อ | 媒体库 | ライブラリ | 보관함 | Thư viện | Pustaka | Mediathek | Bibliothèque | Biblioteca | Biblioteca | Медиатека
equalizer | Equalizer | อีควอไลเซอร์ | 均衡器 | イコライザー | 이퀄라이저 | Bộ chỉnh âm | Ekualiser | Equalizer | Égaliseur | Ecualizador | Equalizador | Эквалайзер
settings | Settings | การตั้งค่า | 设置 | 設定 | 설정 | Cài đặt | Setelan | Einstellungen | Paramètres | Ajustes | Configurações | Настройки
open | Open | เปิด | 打开 | 開く | 열기 | Mở | Buka | Öffnen | Ouvrir | Abrir | Abrir | Открыть
openFiles | Open files | เปิดไฟล์ | 打开文件 | ファイルを開く | 파일 열기 | Mở tệp | Buka file | Dateien öffnen | Ouvrir des fichiers | Abrir archivos | Abrir arquivos | Открыть файлы
openFolder | Open folder | เปิดโฟลเดอร์ | 打开文件夹 | フォルダーを開く | 폴더 열기 | Mở thư mục | Buka folder | Ordner öffnen | Ouvrir un dossier | Abrir carpeta | Abrir pasta | Открыть папку
openUrl | Open link | เปิดลิงก์ | 打开链接 | リンクを開く | 링크 열기 | Mở liên kết | Buka tautan | Link öffnen | Ouvrir un lien | Abrir enlace | Abrir link | Открыть ссылку
showSidebar | Show sidebar | แสดงแถบข้าง | 显示侧栏 | サイドバーを表示 | 사이드바 표시 | Hiện thanh bên | Tampilkan bilah sisi | Seitenleiste zeigen | Afficher le panneau | Mostrar panel | Mostrar painel | Показать панель
hideSidebar | Hide sidebar | ซ่อนแถบข้าง | 隐藏侧栏 | サイドバーを隠す | 사이드바 숨기기 | Ẩn thanh bên | Sembunyikan bilah sisi | Seitenleiste ausblenden | Masquer le panneau | Ocultar panel | Ocultar painel | Скрыть панель
dropHere | Drop to play | วางเพื่อเล่น | 拖放即可播放 | ドロップして再生 | 놓으면 재생 | Thả để phát | Lepas untuk memutar | Zum Abspielen loslassen | Déposer pour lire | Suelta para reproducir | Solte para tocar | Отпустите, чтобы открыть
emptyTitle | What shall we play? | วันนี้เล่นอะไรดี | 想播放什么？ | 何を再生しますか？ | 무엇을 재생할까요? | Hôm nay phát gì nhỉ? | Mau putar apa? | Was soll laufen? | On lance quoi ? | ¿Qué ponemos? | O que vamos tocar? | Что включим?
emptyInfo | Drop music, videos or whole folders here, or open them below. | ลากเพลง วิดีโอ หรือทั้งโฟลเดอร์มาวางที่นี่ หรือเปิดจากปุ่มด้านล่าง | 把音乐、视频或整个文件夹拖到这里，或用下面的按钮打开。 | 音楽、動画、フォルダーをここにドロップするか、下のボタンから開きます。 | 음악, 동영상, 폴더를 여기에 놓거나 아래에서 여세요. | Kéo nhạc, video hoặc cả thư mục vào đây, hoặc mở bằng nút bên dưới. | Seret musik, video, atau folder ke sini, atau buka lewat tombol di bawah. | Musik, Videos oder ganze Ordner hierher ziehen oder unten öffnen. | Déposez ici musique, vidéos ou dossiers, ou ouvrez-les ci-dessous. | Arrastra aquí música, vídeos o carpetas, o ábrelos abajo. | Arraste músicas, vídeos ou pastas para cá, ou abra abaixo. | Перетащите сюда музыку, видео или папки либо откройте их кнопками ниже.
emptyInfoPhone | Open a file, or choose something from the library. | เปิดไฟล์ หรือเลือกจากคลังสื่อ | 打开文件，或从媒体库中选择。 | ファイルを開くか、ライブラリから選んでください。 | 파일을 열거나 보관함에서 고르세요. | Mở tệp hoặc chọn từ thư viện. | Buka file atau pilih dari pustaka. | Datei öffnen oder etwas aus der Mediathek wählen. | Ouvrez un fichier ou choisissez dans la bibliothèque. | Abre un archivo o elige algo de la biblioteca. | Abra um arquivo ou escolha algo da biblioteca. | Откройте файл или выберите что-нибудь в медиатеке.
recent | Recently played | เล่นล่าสุด | 最近播放 | 最近再生した項目 | 최근 재생 | Đã phát gần đây | Baru diputar | Zuletzt gespielt | Lus récemment | Reciente | Tocados recentemente | Недавние
cannotOpen | This file cannot be played. | เล่นไฟล์นี้ไม่ได้ | 无法播放此文件。 | このファイルは再生できません。 | 이 파일은 재생할 수 없습니다. | Không phát được tệp này. | File ini tidak dapat diputar. | Diese Datei lässt sich nicht abspielen. | Impossible de lire ce fichier. | No se puede reproducir este archivo. | Não é possível tocar este arquivo. | Не удаётся воспроизвести этот файл.
# Playing
play | Play | เล่น | 播放 | 再生 | 재생 | Phát | Putar | Wiedergeben | Lire | Reproducir | Tocar | Воспроизвести
pause | Pause | หยุดชั่วคราว | 暂停 | 一時停止 | 일시정지 | Tạm dừng | Jeda | Pause | Pause | Pausa | Pausar | Пауза
playPause | Play or pause | เล่นหรือหยุดชั่วคราว | 播放或暂停 | 再生/一時停止 | 재생 또는 일시정지 | Phát hoặc tạm dừng | Putar atau jeda | Wiedergabe oder Pause | Lire ou pause | Reproducir o pausar | Tocar ou pausar | Воспроизведение или пауза
next | Next | ถัดไป | 下一个 | 次へ | 다음 | Tiếp theo | Berikutnya | Weiter | Suivant | Siguiente | Próximo | Следующий
previous | Previous | ก่อนหน้า | 上一个 | 前へ | 이전 | Trước đó | Sebelumnya | Zurück | Précédent | Anterior | Anterior | Предыдущий
shuffle | Shuffle | สุ่มเล่น | 随机播放 | シャッフル | 무작위 재생 | Phát ngẫu nhiên | Acak | Zufallswiedergabe | Aléatoire | Aleatorio | Aleatório | Случайный порядок
repeat_off | Repeat is off | ไม่เล่นซ้ำ | 不循环 | リピートなし | 반복 안 함 | Không lặp lại | Tidak mengulang | Keine Wiederholung | Sans répétition | Sin repetir | Sem repetição | Без повтора
repeat_all | Repeating the queue | เล่นซ้ำทั้งคิว | 列表循环 | 全曲リピート | 전체 반복 | Lặp lại hàng đợi | Mengulang antrean | Warteschlange wiederholen | Répéter la file | Repetir la cola | Repetindo a fila | Повтор очереди
repeat_one | Repeating this one | เล่นซ้ำรายการนี้ | 单曲循环 | 1曲リピート | 한 곡 반복 | Lặp lại bài này | Mengulang yang ini | Diesen Titel wiederholen | Répéter ce titre | Repetir este | Repetindo este | Повтор одного
volume | Volume | ระดับเสียง | 音量 | 音量 | 음량 | Âm lượng | Volume | Lautstärke | Volume | Volumen | Volume | Громкость
mute | Mute | ปิดเสียง | 静音 | ミュート | 음소거 | Tắt tiếng | Bisukan | Stumm | Muet | Silenciar | Silenciar | Без звука
fullscreen | Full screen | เต็มจอ | 全屏 | 全画面 | 전체 화면 | Toàn màn hình | Layar penuh | Vollbild | Plein écran | Pantalla completa | Tela cheia | Во весь экран
speed | Speed | ความเร็ว | 速度 | 速度 | 속도 | Tốc độ | Kecepatan | Tempo | Vitesse | Velocidad | Velocidade | Скорость
more | More | เพิ่มเติม | 更多 | その他 | 더보기 | Thêm | Lainnya | Mehr | Plus | Más | Mais | Ещё
off | Off | ปิด | 关闭 | オフ | 끄기 | Tắt | Mati | Aus | Désactivé | No | Desligado | Выкл.
close | Close | ปิด | 关闭 | 閉じる | 닫기 | Đóng | Tutup | Schließen | Fermer | Cerrar | Fechar | Закрыть
seek5 | Back or forward 5 seconds | ถอยหรือข้าม 5 วินาที | 后退或前进 5 秒 | 5秒戻る/進む | 5초 뒤로/앞으로 | Lùi hoặc tới 5 giây | Mundur atau maju 5 detik | 5 Sekunden zurück oder vor | Reculer ou avancer de 5 s | Atrás o adelante 5 s | Voltar ou avançar 5 s | Назад или вперёд на 5 с
seek60 | Back or forward 1 minute | ถอยหรือข้าม 1 นาที | 后退或前进 1 分钟 | 1分戻る/進む | 1분 뒤로/앞으로 | Lùi hoặc tới 1 phút | Mundur atau maju 1 menit | 1 Minute zurück oder vor | Reculer ou avancer d'1 min | Atrás o adelante 1 min | Voltar ou avançar 1 min | Назад или вперёд на 1 мин
frameStep | Frame by frame | ทีละเฟรม | 逐帧 | コマ送り | 프레임 단위 | Từng khung hình | Per bingkai | Bild für Bild | Image par image | Fotograma a fotograma | Quadro a quadro | Покадрово
loopA | Repeat a part: set start | เล่นซ้ำบางช่วง: ตั้งจุดเริ่ม | 片段循环：设起点 | 区間リピート: 開始点 | 구간 반복: 시작점 | Lặp đoạn: đặt đầu | Ulangi bagian: tentukan awal | Abschnitt wiederholen: Anfang | Répéter un passage : début | Repetir parte: inicio | Repetir trecho: início | Повтор отрезка: начало
loopB | Repeat a part: set end | เล่นซ้ำบางช่วง: ตั้งจุดจบ | 片段循环：设终点 | 区間リピート: 終了点 | 구간 반복: 끝점 | Lặp đoạn: đặt cuối | Ulangi bagian: tentukan akhir | Abschnitt wiederholen: Ende | Répéter un passage : fin | Repetir parte: final | Repetir trecho: fim | Повтор отрезка: конец
loopOff | Stop repeating the part | เลิกเล่นซ้ำช่วงนี้ | 取消片段循环 | 区間リピートを解除 | 구간 반복 해제 | Ngừng lặp đoạn | Berhenti mengulang bagian | Abschnitt nicht mehr wiederholen | Arrêter la répétition | Dejar de repetir la parte | Parar de repetir o trecho | Отменить повтор отрезка
chapters | Chapters | บท | 章节 | チャプター | 챕터 | Chương | Bab | Kapitel | Chapitres | Capítulos | Capítulos | Главы
sleep | Sleep timer | ตั้งเวลาปิด | 睡眠定时 | スリープタイマー | 취침 타이머 | Hẹn giờ tắt | Pengatur waktu tidur | Schlaf-Timer | Minuterie de veille | Temporizador | Temporizador | Таймер сна
minutes | {0} minutes | {0} นาที | {0} 分钟 | {0}分 | {0}분 | {0} phút | {0} menit | {0} Minuten | {0} minutes | {0} minutos | {0} minutos | {0} мин
subtitles | Subtitles | คำบรรยาย | 字幕 | 字幕 | 자막 | Phụ đề | Subtitel | Untertitel | Sous-titres | Subtítulos | Legendas | Субтитры
openSubtitles | Open subtitle file | เปิดไฟล์คำบรรยาย | 打开字幕文件 | 字幕ファイルを開く | 자막 파일 열기 | Mở tệp phụ đề | Buka file subtitel | Untertiteldatei öffnen | Ouvrir des sous-titres | Abrir subtítulos | Abrir legenda | Открыть субтитры
soundTrack | Sound track | แทร็กเสียง | 音轨 | 音声トラック | 오디오 트랙 | Bản âm thanh | Trek audio | Tonspur | Piste audio | Pista de audio | Faixa de áudio | Звуковая дорожка
subtitlesAndSound | Subtitles and sound track | คำบรรยายและแทร็กเสียง | 字幕和音轨 | 字幕と音声 | 자막 및 오디오 | Phụ đề và âm thanh | Subtitel dan trek audio | Untertitel und Tonspur | Sous-titres et piste audio | Subtítulos y audio | Legendas e áudio | Субтитры и звук
track | Track {0} | แทร็ก {0} | 轨道 {0} | トラック {0} | 트랙 {0} | Bản {0} | Trek {0} | Spur {0} | Piste {0} | Pista {0} | Faixa {0} | Дорожка {0}
snapshot | Save this frame | บันทึกภาพนี้ | 保存当前画面 | この場面を保存 | 현재 화면 저장 | Lưu khung hình | Simpan bingkai ini | Bild speichern | Enregistrer l'image | Guardar fotograma | Salvar quadro | Сохранить кадр
snapshotSaved | Saved: {0} | บันทึกแล้ว: {0} | 已保存：{0} | 保存しました: {0} | 저장됨: {0} | Đã lưu: {0} | Tersimpan: {0} | Gespeichert: {0} | Enregistré : {0} | Guardado: {0} | Salvo: {0} | Сохранено: {0}
snapshotFailed | The frame could not be saved. | บันทึกภาพไม่สำเร็จ | 无法保存画面。 | 保存できませんでした。 | 저장하지 못했습니다. | Không lưu được khung hình. | Bingkai tidak dapat disimpan. | Das Bild konnte nicht gespeichert werden. | Impossible d'enregistrer l'image. | No se pudo guardar el fotograma. | Não foi possível salvar o quadro. | Не удалось сохранить кадр.
picture | Picture and subtitles | ภาพและคำบรรยาย | 画面与字幕 | 映像と字幕 | 화면 및 자막 | Hình ảnh và phụ đề | Gambar dan subtitel | Bild und Untertitel | Image et sous-titres | Imagen y subtítulos | Imagem e legendas | Изображение и субтитры
brightness | Brightness | ความสว่าง | 亮度 | 明るさ | 밝기 | Độ sáng | Kecerahan | Helligkeit | Luminosité | Brillo | Brilho | Яркость
contrast | Contrast | คอนทราสต์ | 对比度 | コントラスト | 대비 | Tương phản | Kontras | Kontrast | Contraste | Contraste | Contraste | Контраст
saturation | Saturation | ความอิ่มสี | 饱和度 | 彩度 | 채도 | Độ bão hòa | Saturasi | Sättigung | Saturation | Saturación | Saturação | Насыщенность
gamma | Gamma | แกมมา | 伽马 | ガンマ | 감마 | Gamma | Gamma | Gamma | Gamma | Gamma | Gama | Гамма
hue | Hue | โทนสี | 色调 | 色相 | 색조 | Sắc độ | Rona | Farbton | Teinte | Tono | Matiz | Оттенок
shapeOwn | Original shape | สัดส่วนเดิม | 原始比例 | 元の比率 | 원본 비율 | Tỷ lệ gốc | Rasio asli | Originalformat | Format d'origine | Formato original | Formato original | Исходный формат
shapeFill | Fill | เต็มพื้นที่ | 填满 | 画面いっぱい | 채우기 | Lấp đầy | Penuhi | Füllen | Remplir | Rellenar | Preencher | Заполнить
rotate | Rotate | หมุน | 旋转 | 回転 | 회전 | Xoay | Putar arah | Drehen | Pivoter | Girar | Girar | Повернуть
subSize | Subtitle size | ขนาดคำบรรยาย | 字幕大小 | 字幕の大きさ | 자막 크기 | Cỡ phụ đề | Ukuran subtitel | Untertitelgröße | Taille sous-titres | Tamaño subtítulos | Tamanho da legenda | Размер субтитров
subDelay | Subtitle delay | หน่วงคำบรรยาย | 字幕延迟 | 字幕の遅れ | 자막 지연 | Trễ phụ đề | Jeda subtitel | Untertitel-Versatz | Décalage sous-titres | Retraso subtítulos | Atraso da legenda | Задержка субтитров
soundDelay | Sound delay | หน่วงเสียง | 声音延迟 | 音声の遅れ | 소리 지연 | Trễ âm thanh | Jeda suara | Ton-Versatz | Décalage du son | Retraso del sonido | Atraso do som | Задержка звука
pip | Small window over other apps | หน้าต่างเล็กเหนือแอปอื่น | 画中画 | ピクチャー イン ピクチャー | 화면 속 화면 | Hình trong hình | Gambar dalam gambar | Bild im Bild | Image dans l'image | Imagen en imagen | Picture-in-picture | Картинка в картинке
onTop | Keep window on top | ให้หน้าต่างอยู่บนสุด | 窗口置顶 | 常に手前に表示 | 항상 위에 표시 | Luôn ở trên cùng | Selalu di atas | Fenster im Vordergrund | Fenêtre au premier plan | Ventana siempre visible | Janela sempre visível | Поверх других окон
details | File details | รายละเอียดไฟล์ | 文件详情 | ファイルの詳細 | 파일 정보 | Chi tiết tệp | Detail file | Dateidetails | Détails du fichier | Detalles del archivo | Detalhes do arquivo | Сведения о файле
d_file | File | ไฟล์ | 文件 | ファイル | 파일 | Tệp | File | Datei | Fichier | Archivo | Arquivo | Файл
d_format | Format | รูปแบบ | 格式 | 形式 | 형식 | Định dạng | Format | Format | Format | Formato | Formato | Формат
d_video | Video | ภาพ | 视频 | 映像 | 비디오 | Video | Video | Video | Vidéo | Vídeo | Vídeo | Видео
d_decoder | Decoded by | ถอดรหัสด้วย | 解码方式 | デコード | 디코딩 | Giải mã bằng | Didekode oleh | Dekodiert mit | Décodé par | Descodificado por | Decodificado por | Декодирование
d_audio | Audio | เสียง | 音频 | 音声 | 오디오 | Âm thanh | Audio | Audio | Audio | Audio | Áudio | Аудио
d_title | Title | ชื่อ | 标题 | タイトル | 제목 | Tên | Judul | Titel | Titre | Título | Título | Название
d_artist | Artist | ศิลปิน | 艺术家 | アーティスト | 아티스트 | Nghệ sĩ | Artis | Interpret | Artiste | Artista | Artista | Исполнитель
d_album | Album | อัลบั้ม | 专辑 | アルバム | 앨범 | Album | Album | Album | Album | Álbum | Álbum | Альбом
d_date | Date | วันที่ | 日期 | 日付 | 날짜 | Ngày | Tanggal | Datum | Date | Fecha | Data | Дата
d_genre | Genre | แนวเพลง | 流派 | ジャンル | 장르 | Thể loại | Genre | Genre | Genre | Género | Gênero | Жанр
d_track | Track | ลำดับที่ | 曲目 | トラック | 트랙 | Bài số | Trek | Titelnummer | Piste | Pista | Faixa | Номер
d_composer | Composer | ผู้แต่ง | 作曲 | 作曲者 | 작곡가 | Nhạc sĩ | Komponis | Komponist | Compositeur | Compositor | Compositor | Композитор
d_engine | Engine | เอนจิน | 引擎 | エンジン | 엔진 | Bộ phát | Mesin | Engine | Moteur | Motor | Motor | Движок
# Queue, lists, library
queue | Queue | คิว | 播放队列 | 再生キュー | 대기열 | Hàng đợi | Antrean | Warteschlange | File d'attente | Cola | Fila | Очередь
queueEmpty | What you open appears here. | สิ่งที่เปิดจะมาอยู่ที่นี่ | 打开的内容会显示在这里。 | 開いたものがここに並びます。 | 연 항목이 여기에 표시됩니다. | Những gì bạn mở sẽ ở đây. | Yang Anda buka muncul di sini. | Was du öffnest, erscheint hier. | Ce que vous ouvrez apparaît ici. | Lo que abras aparece aquí. | O que você abrir aparece aqui. | Здесь появится то, что вы откроете.
addFiles | Add files | เพิ่มไฟล์ | 添加文件 | ファイルを追加 | 파일 추가 | Thêm tệp | Tambah file | Dateien hinzufügen | Ajouter des fichiers | Añadir archivos | Adicionar arquivos | Добавить файлы
saveQueue | Save as playlist | บันทึกเป็นเพลย์ลิสต์ | 存为播放列表 | プレイリストに保存 | 재생목록으로 저장 | Lưu thành danh sách phát | Simpan sebagai daftar putar | Als Playlist speichern | Enregistrer en playlist | Guardar como lista | Salvar como playlist | Сохранить как плейлист
clearQueue | Clear queue | ล้างคิว | 清空队列 | キューを空にする | 대기열 비우기 | Xóa hàng đợi | Kosongkan antrean | Warteschlange leeren | Vider la file | Vaciar cola | Limpar fila | Очистить очередь
lists | Playlists | เพลย์ลิสต์ | 播放列表 | プレイリスト | 재생목록 | Danh sách phát | Daftar putar | Playlists | Playlists | Listas | Playlists | Плейлисты
newList | New playlist | สร้างเพลย์ลิสต์ | 新建播放列表 | 新しいプレイリスト | 새 재생목록 | Danh sách phát mới | Daftar putar baru | Neue Playlist | Nouvelle playlist | Nueva lista | Nova playlist | Новый плейлист
listName | Playlist name | ชื่อเพลย์ลิสต์ | 播放列表名称 | プレイリスト名 | 재생목록 이름 | Tên danh sách phát | Nama daftar putar | Name der Playlist | Nom de la playlist | Nombre de la lista | Nome da playlist | Название плейлиста
listEmpty | Add files from the library with "Add to playlist". | เพิ่มไฟล์จากคลังสื่อด้วยเมนู "เพิ่มลงเพลย์ลิสต์" | 在媒体库中用“添加到播放列表”加入文件。 | ライブラリの「プレイリストに追加」で追加できます。 | 보관함에서 "재생목록에 추가"로 넣으세요. | Thêm tệp từ thư viện bằng "Thêm vào danh sách phát". | Tambahkan file dari pustaka lewat "Tambah ke daftar putar". | Dateien aus der Mediathek mit „Zur Playlist hinzufügen“ aufnehmen. | Ajoutez des fichiers depuis la bibliothèque avec « Ajouter à la playlist ». | Añade archivos desde la biblioteca con «Añadir a lista». | Adicione arquivos da biblioteca com "Adicionar à playlist". | Добавьте файлы из медиатеки командой «Добавить в плейлист».
listDeleted | Deleted {0} | ลบ {0} แล้ว | 已删除 {0} | {0} を削除しました | {0} 삭제됨 | Đã xóa {0} | {0} dihapus | {0} gelöscht | {0} supprimée | {0} eliminada | {0} excluída | Удалено: {0}
deleteList | Delete playlist | ลบเพลย์ลิสต์ | 删除播放列表 | プレイリストを削除 | 재생목록 삭제 | Xóa danh sách phát | Hapus daftar putar | Playlist löschen | Supprimer la playlist | Eliminar lista | Excluir playlist | Удалить плейлист
exportList | Export as M3U8 | ส่งออกเป็น M3U8 | 导出为 M3U8 | M3U8 に書き出す | M3U8로 내보내기 | Xuất ra M3U8 | Ekspor ke M3U8 | Als M3U8 exportieren | Exporter en M3U8 | Exportar como M3U8 | Exportar como M3U8 | Экспорт в M3U8
undo | Undo | เลิกทำ | 撤销 | 元に戻す | 실행 취소 | Hoàn tác | Urungkan | Rückgängig | Annuler | Deshacer | Desfazer | Отменить
rename | Rename | เปลี่ยนชื่อ | 重命名 | 名前を変更 | 이름 바꾸기 | Đổi tên | Ganti nama | Umbenennen | Renommer | Renombrar | Renomear | Переименовать
remove | Remove | นำออก | 移除 | 取り除く | 제거 | Bỏ ra | Keluarkan | Entfernen | Retirer | Quitar | Remover | Убрать
delete | Delete | ลบ | 删除 | 削除 | 삭제 | Xóa | Hapus | Löschen | Supprimer | Eliminar | Excluir | Удалить
save | Save | บันทึก | 保存 | 保存 | 저장 | Lưu | Simpan | Speichern | Enregistrer | Guardar | Salvar | Сохранить
saved | Saved | บันทึกแล้ว | 已保存 | 保存しました | 저장됨 | Đã lưu | Tersimpan | Gespeichert | Enregistré | Guardado | Salvo | Сохранено
name | Name | ชื่อ | 名称 | 名前 | 이름 | Tên | Nama | Name | Nom | Nombre | Nome | Название
added | Added | เพิ่มแล้ว | 已添加 | 追加しました | 추가됨 | Đã thêm | Ditambahkan | Hinzugefügt | Ajouté | Añadido | Adicionado | Добавлено
playNext | Play next | เล่นเป็นรายการถัดไป | 下一个播放 | 次に再生 | 다음에 재생 | Phát tiếp theo | Putar setelah ini | Als Nächstes spielen | Lire ensuite | Reproducir después | Tocar em seguida | Играть следующим
addToQueue | Add to queue | เพิ่มลงคิว | 添加到队列 | キューに追加 | 대기열에 추가 | Thêm vào hàng đợi | Tambah ke antrean | Zur Warteschlange | Ajouter à la file | Añadir a la cola | Adicionar à fila | Добавить в очередь
addToList | Add to playlist | เพิ่มลงเพลย์ลิสต์ | 添加到播放列表 | プレイリストに追加 | 재생목록에 추가 | Thêm vào danh sách phát | Tambah ke daftar putar | Zur Playlist hinzufügen | Ajouter à la playlist | Añadir a lista | Adicionar à playlist | Добавить в плейлист
showInFolder | Show in folder | แสดงในโฟลเดอร์ | 在文件夹中显示 | フォルダーで表示 | 폴더에서 보기 | Hiện trong thư mục | Tampilkan di folder | Im Ordner zeigen | Afficher dans le dossier | Mostrar en la carpeta | Mostrar na pasta | Показать в папке
search | Search | ค้นหา | 搜索 | 検索 | 검색 | Tìm kiếm | Cari | Suchen | Rechercher | Buscar | Buscar | Поиск
k_all | All | ทั้งหมด | 全部 | すべて | 전체 | Tất cả | Semua | Alle | Tout | Todo | Tudo | Все
k_music | Music | เพลง | 音乐 | 音楽 | 음악 | Nhạc | Musik | Musik | Musique | Música | Música | Музыка
k_film | Videos | วิดีโอ | 视频 | 動画 | 동영상 | Video | Video | Videos | Vidéos | Vídeos | Vídeos | Видео
sort | Sort | เรียงลำดับ | 排序 | 並べ替え | 정렬 | Sắp xếp | Urutkan | Sortieren | Trier | Ordenar | Ordenar | Сортировка
o_name | By name | ตามชื่อ | 按名称 | 名前順 | 이름순 | Theo tên | Menurut nama | Nach Name | Par nom | Por nombre | Por nome | По названию
o_folder | By folder | ตามโฟลเดอร์ | 按文件夹 | フォルダー順 | 폴더순 | Theo thư mục | Menurut folder | Nach Ordner | Par dossier | Por carpeta | Por pasta | По папкам
o_newest | Newest first | ใหม่ล่าสุดก่อน | 最新优先 | 新しい順 | 최신순 | Mới nhất trước | Terbaru dulu | Neueste zuerst | Plus récents d'abord | Más recientes | Mais recentes | Сначала новые
addFolder | Add folder | เพิ่มโฟลเดอร์ | 添加文件夹 | フォルダーを追加 | 폴더 추가 | Thêm thư mục | Tambah folder | Ordner hinzufügen | Ajouter un dossier | Añadir carpeta | Adicionar pasta | Добавить папку
rescan | Look for new files | ค้นหาไฟล์ใหม่ | 查找新文件 | 新しいファイルを探す | 새 파일 찾기 | Tìm tệp mới | Cari file baru | Nach neuen Dateien suchen | Chercher de nouveaux fichiers | Buscar archivos nuevos | Procurar novos arquivos | Найти новые файлы
playAll | Play all | เล่นทั้งหมด | 全部播放 | すべて再生 | 모두 재생 | Phát tất cả | Putar semua | Alle abspielen | Tout lire | Reproducir todo | Tocar tudo | Воспроизвести все
playFolder | Play this folder | เล่นโฟลเดอร์นี้ | 播放此文件夹 | このフォルダーを再生 | 이 폴더 재생 | Phát thư mục này | Putar folder ini | Diesen Ordner abspielen | Lire ce dossier | Reproducir esta carpeta | Tocar esta pasta | Воспроизвести папку
files | {0} files | {0} ไฟล์ | {0} 个文件 | {0} 個のファイル | 파일 {0}개 | {0} tệp | {0} file | {0} Dateien | {0} fichiers | {0} archivos | {0} arquivos | Файлов: {0}
libraryEmpty | Add the folders where your music and videos are. | เพิ่มโฟลเดอร์ที่เก็บเพลงและวิดีโอของคุณ | 添加存放音乐和视频的文件夹。 | 音楽や動画のあるフォルダーを追加してください。 | 음악과 동영상이 있는 폴더를 추가하세요. | Thêm các thư mục chứa nhạc và video của bạn. | Tambahkan folder tempat musik dan video Anda. | Füge die Ordner mit deiner Musik und deinen Videos hinzu. | Ajoutez les dossiers de votre musique et de vos vidéos. | Añade las carpetas de tu música y tus vídeos. | Adicione as pastas das suas músicas e vídeos. | Добавьте папки с музыкой и видео.
nothingFound | Nothing found. | ไม่พบไฟล์ | 没有找到。 | 見つかりませんでした。 | 찾은 항목이 없습니다. | Không tìm thấy gì. | Tidak ditemukan. | Nichts gefunden. | Aucun résultat. | No se encontró nada. | Nada encontrado. | Ничего не найдено.
accessInfo | Allow access to music and videos to see them here. The files stay on this device. | อนุญาตให้เข้าถึงเพลงและวิดีโอเพื่อแสดงที่นี่ ไฟล์จะอยู่ในเครื่องนี้เท่านั้น | 允许访问音乐和视频后即可在此显示。文件只留在本设备。 | 音楽と動画へのアクセスを許可すると表示されます。ファイルはこの端末から出ません。 | 음악과 동영상 접근을 허용하면 여기에 표시됩니다. 파일은 이 기기에만 남습니다. | Cho phép truy cập nhạc và video để xem ở đây. Tệp vẫn ở trên thiết bị này. | Izinkan akses ke musik dan video untuk melihatnya di sini. File tetap di perangkat ini. | Erlaube den Zugriff auf Musik und Videos, um sie hier zu sehen. Die Dateien bleiben auf diesem Gerät. | Autorisez l'accès à la musique et aux vidéos pour les voir ici. Les fichiers restent sur cet appareil. | Permite el acceso a música y vídeos para verlos aquí. Los archivos no salen de este dispositivo. | Permita o acesso a músicas e vídeos para vê-los aqui. Os arquivos ficam neste aparelho. | Разрешите доступ к музыке и видео, чтобы видеть их здесь. Файлы остаются на устройстве.
allow | Allow | อนุญาต | 允许 | 許可 | 허용 | Cho phép | Izinkan | Erlauben | Autoriser | Permitir | Permitir | Разрешить
# Equalizer
bands | {0} bands | {0} แถบ | {0} 段 | {0}バンド | {0}밴드 | {0} dải | {0} pita | {0} Bänder | {0} bandes | {0} bandas | {0} bandas | {0} полос
parametric | Parametric | กำหนดเอง | 参数式 | パラメトリック | 파라메트릭 | Tham số | Parametrik | Parametrisch | Paramétrique | Paramétrico | Paramétrico | Параметрический
savePreset | Save as preset | บันทึกเป็นพรีเซ็ต | 存为预设 | プリセットに保存 | 프리셋으로 저장 | Lưu thành mẫu | Simpan sebagai preset | Als Preset speichern | Enregistrer en préréglage | Guardar como preajuste | Salvar como predefinição | Сохранить пресет
reset | Reset | ตั้งค่าใหม่ | 重置 | リセット | 초기화 | Đặt lại | Atur ulang | Zurücksetzen | Réinitialiser | Restablecer | Redefinir | Сбросить
importEq | Import settings (AutoEq, Equalizer APO) | นำเข้าการตั้งค่า (AutoEq, Equalizer APO) | 导入设置（AutoEq、Equalizer APO） | 設定を読み込む (AutoEq, Equalizer APO) | 설정 가져오기 (AutoEq, Equalizer APO) | Nhập cài đặt (AutoEq, Equalizer APO) | Impor setelan (AutoEq, Equalizer APO) | Einstellungen importieren (AutoEq, Equalizer APO) | Importer (AutoEq, Equalizer APO) | Importar ajustes (AutoEq, Equalizer APO) | Importar ajustes (AutoEq, Equalizer APO) | Импорт настроек (AutoEq, Equalizer APO)
exportEq | Export settings | ส่งออกการตั้งค่า | 导出设置 | 設定を書き出す | 설정 내보내기 | Xuất cài đặt | Ekspor setelan | Einstellungen exportieren | Exporter les réglages | Exportar ajustes | Exportar ajustes | Экспорт настроек
eqFileBad | There are no equalizer settings in this file. | ไม่พบการตั้งค่าอีควอไลเซอร์ในไฟล์นี้ | 此文件中没有均衡器设置。 | このファイルにイコライザー設定はありません。 | 이 파일에는 이퀄라이저 설정이 없습니다. | Tệp này không có cài đặt chỉnh âm. | Tidak ada setelan ekualiser di file ini. | Diese Datei enthält keine Equalizer-Einstellungen. | Ce fichier ne contient aucun réglage d'égaliseur. | Este archivo no contiene ajustes de ecualizador. | Este arquivo não contém ajustes de equalizador. | В этом файле нет настроек эквалайзера.
ownSetting | My setting | ปรับเอง | 自定义 | カスタム | 사용자 설정 | Tự chỉnh | Setelan sendiri | Eigene Einstellung | Personnalisé | Personalizado | Personalizado | Своя настройка
addBand | Add band | เพิ่มแถบ | 添加频段 | バンドを追加 | 밴드 추가 | Thêm dải | Tambah pita | Band hinzufügen | Ajouter une bande | Añadir banda | Adicionar banda | Добавить полосу
bandOn | Band on | เปิดใช้แถบนี้ | 启用频段 | バンドを使う | 밴드 사용 | Bật dải | Pita aktif | Band an | Bande active | Banda activa | Banda ativa | Полоса вкл.
frequency | Frequency | ความถี่ | 频率 | 周波数 | 주파수 | Tần số | Frekuensi | Frequenz | Fréquence | Frecuencia | Frequência | Частота
gain | Gain | เพิ่ม/ลด | 增益 | ゲイン | 게인 | Độ lợi | Penguatan | Verstärkung | Gain | Ganancia | Ganho | Усиление
t_peak | Peak | ยอดเดี่ยว | 峰值 | ピーク | 피크 | Đỉnh | Puncak | Glocke | Cloche | Pico | Pico | Пик
t_lowShelf | Low shelf | ยกย่านต่ำ | 低架 | ローシェルフ | 로우 셸프 | Kệ thấp | Low shelf | Low-Shelf | Plateau grave | Estante grave | Prateleira grave | Низкая полка
t_highShelf | High shelf | ยกย่านสูง | 高架 | ハイシェルフ | 하이 셸프 | Kệ cao | High shelf | High-Shelf | Plateau aigu | Estante agudo | Prateleira aguda | Высокая полка
t_lowPass | Low pass | ตัดย่านสูง | 低通 | ローパス | 로우 패스 | Lọc thông thấp | Low pass | Tiefpass | Passe-bas | Paso bajo | Passa-baixa | ФНЧ
t_highPass | High pass | ตัดย่านต่ำ | 高通 | ハイパス | 하이 패스 | Lọc thông cao | High pass | Hochpass | Passe-haut | Paso alto | Passa-alta | ФВЧ
freeHint | Drag a point to move it, scroll on it to make it wider or narrower, double-click the graph to add one. | ลากจุดเพื่อปรับ เลื่อนล้อเมาส์บนจุดเพื่อให้กว้างหรือแคบ ดับเบิลคลิกบนกราฟเพื่อเพิ่มจุด | 拖动圆点调整，在圆点上滚动可变宽或变窄，双击图表添加圆点。 | 点をドラッグで移動、点の上でスクロールすると幅が変わり、ダブルクリックで追加します。 | 점을 끌어 옮기고, 점 위에서 스크롤해 폭을 바꾸고, 그래프를 두 번 클릭해 추가하세요. | Kéo điểm để di chuyển, cuộn trên điểm để rộng hay hẹp hơn, nhấp đúp vào đồ thị để thêm. | Seret titik untuk memindahkan, gulir di atasnya untuk melebarkan atau menyempitkan, klik ganda grafik untuk menambah. | Punkt ziehen zum Verschieben, darauf scrollen für die Breite, Doppelklick ins Diagramm fügt einen hinzu. | Glissez un point pour le déplacer, défilez dessus pour l'élargir, double-cliquez sur le graphique pour en ajouter. | Arrastra un punto para moverlo, usa la rueda sobre él para ensancharlo y haz doble clic en el gráfico para añadir otro. | Arraste um ponto para movê-lo, role sobre ele para alargar ou estreitar, clique duas vezes no gráfico para adicionar. | Перетащите точку, прокрутите над ней, чтобы изменить ширину, дважды щёлкните график, чтобы добавить.
preamp | Preamp | ปรีแอมป์ | 前级增益 | プリアンプ | 프리앰프 | Tiền khuếch đại | Preamp | Vorverstärker | Préampli | Preamplificador | Pré-amplificador | Предусиление
autoLevel | Prevent distortion | ป้องกันเสียงแตก | 防止失真 | 音割れを防ぐ | 왜곡 방지 | Chống méo tiếng | Cegah distorsi | Verzerrung verhindern | Éviter la distorsion | Evitar distorsión | Evitar distorção | Без искажений
autoLevelInfo | Lowers the sound just enough for the raised bands. | ลดเสียงรวมลงเท่าที่จำเป็นสำหรับย่านที่เพิ่ม | 按提升的频段适当降低总音量。 | 上げた帯域に合わせて全体の音量を下げます。 | 올린 대역만큼 전체 음량을 낮춥니다. | Giảm âm lượng vừa đủ cho các dải được tăng. | Menurunkan suara secukupnya untuk pita yang dinaikkan. | Senkt den Ton gerade so weit wie für die angehobenen Bänder nötig. | Baisse le son juste assez pour les bandes relevées. | Baja el sonido lo justo para las bandas elevadas. | Reduz o som só o necessário para as bandas elevadas. | Снижает громкость ровно настолько, насколько подняты полосы.
autoLevelNow | Now {0} dB | ตอนนี้ {0} dB | 当前 {0} dB | 現在 {0} dB | 현재 {0} dB | Hiện {0} dB | Sekarang {0} dB | Jetzt {0} dB | Actuellement {0} dB | Ahora {0} dB | Agora {0} dB | Сейчас {0} дБ
doubleReset | Double-click to reset | ดับเบิลคลิกเพื่อคืนค่า | 双击重置 | ダブルクリックでリセット | 두 번 클릭해 초기화 | Nhấp đúp để đặt lại | Klik ganda untuk mengatur ulang | Doppelklick setzt zurück | Double-clic pour réinitialiser | Doble clic para restablecer | Clique duas vezes para redefinir | Двойной щелчок сбрасывает
curve | Graph of the equalizer | กราฟของอีควอไลเซอร์ | 均衡器曲线图 | イコライザーのグラフ | 이퀄라이저 그래프 | Đồ thị bộ chỉnh âm | Grafik ekualiser | Equalizer-Kurve | Courbe de l'égaliseur | Gráfico del ecualizador | Gráfico do equalizador | График эквалайзера
effects | Effects | เอฟเฟกต์ | 效果 | エフェクト | 효과 | Hiệu ứng | Efek | Effekte | Effets | Efectos | Efeitos | Эффекты
bass | Bass | เสียงทุ้ม | 低音 | 低音 | 저음 | Âm trầm | Bas | Bass | Graves | Graves | Graves | Низкие
treble | Treble | เสียงแหลม | 高音 | 高音 | 고음 | Âm bổng | Trebel | Höhen | Aigus | Agudos | Agudos | Высокие
width | Stereo width | ความกว้างสเตอริโอ | 立体声宽度 | ステレオ幅 | 스테레오 폭 | Độ rộng stereo | Lebar stereo | Stereobreite | Largeur stéréo | Amplitud estéreo | Largura estéreo | Ширина стерео
balance | Balance | สมดุลซ้ายขวา | 左右平衡 | バランス | 좌우 균형 | Cân bằng | Keseimbangan | Balance | Balance | Balance | Balanço | Баланс
keepPitch | Keep the pitch | คงระดับเสียงเดิม | 保持音高 | 音程を保つ | 음높이 유지 | Giữ cao độ | Pertahankan nada | Tonhöhe halten | Conserver la hauteur | Mantener el tono | Manter o tom | Сохранять тон
keepPitchInfo | Voices stay natural at other speeds. | เสียงพูดยังเป็นธรรมชาติแม้เปลี่ยนความเร็ว | 变速时人声仍自然。 | 速度を変えても声が自然に聞こえます。 | 속도를 바꿔도 목소리가 자연스럽습니다. | Giọng nói vẫn tự nhiên khi đổi tốc độ. | Suara tetap alami pada kecepatan lain. | Stimmen bleiben bei anderem Tempo natürlich. | Les voix restent naturelles à d'autres vitesses. | Las voces suenan naturales a otra velocidad. | As vozes ficam naturais em outras velocidades. | Голоса звучат естественно на любой скорости.
night | Night mode | โหมดกลางคืน | 夜间模式 | ナイトモード | 야간 모드 | Chế độ ban đêm | Mode malam | Nachtmodus | Mode nuit | Modo noche | Modo noturno | Ночной режим
nightInfo | Quiet parts louder, loud parts softer. | เสียงเบาดังขึ้น เสียงดังเบาลง | 小声变大，大声变小。 | 小さい音は大きく、大きい音は小さく。 | 작은 소리는 크게, 큰 소리는 작게. | Đoạn nhỏ to hơn, đoạn to nhỏ lại. | Bagian pelan lebih keras, bagian keras lebih pelan. | Leises lauter, Lautes leiser. | Les passages faibles plus forts, les forts plus doux. | Lo bajo más alto y lo alto más bajo. | Partes baixas mais altas, partes altas mais baixas. | Тихое громче, громкое тише.
level | Even loudness | ปรับความดังให้เท่ากัน | 音量均衡 | 音量をそろえる | 음량 고르게 | Cân bằng độ to | Ratakan kenyaringan | Gleiche Lautheit | Volume uniforme | Volumen uniforme | Volume uniforme | Ровная громкость
levelInfo | Songs and films play equally loud. | เพลงและหนังดังใกล้เคียงกัน | 歌曲和影片的响度一致。 | 曲や映画の音量差を減らします。 | 노래와 영화가 비슷한 크기로 들립니다. | Nhạc và phim to đều nhau. | Lagu dan film sama kerasnya. | Lieder und Filme sind gleich laut. | Chansons et films au même niveau. | Canciones y películas suenan igual de fuerte. | Músicas e filmes no mesmo volume. | Песни и фильмы звучат одинаково громко.
crossfeed | Headphone crossfeed | ผสมซ้ายขวาสำหรับหูฟัง | 耳机交叉馈送 | ヘッドホン・クロスフィード | 헤드폰 크로스피드 | Trộn kênh cho tai nghe | Crossfeed headphone | Kopfhörer-Crossfeed | Crossfeed pour casque | Crossfeed para auriculares | Crossfeed para fones | Кроссфид для наушников
crossfeedInfo | Sounds more like speakers in a room. | ให้ความรู้สึกเหมือนฟังจากลำโพงในห้อง | 听起来更像房间里的音箱。 | 部屋のスピーカーのように聞こえます。 | 방 안의 스피커처럼 들립니다. | Nghe giống loa trong phòng hơn. | Terdengar seperti speaker di ruangan. | Klingt eher wie Lautsprecher im Raum. | Proche du son d'enceintes dans une pièce. | Suena más como altavoces en una sala. | Soa mais como caixas de som na sala. | Звучит как колонки в комнате.
mono | Mono | โมโน | 单声道 | モノラル | 모노 | Đơn âm | Mono | Mono | Mono | Mono | Mono | Моно
monoInfo | Both sides play the same, for listening with one ear. | สองข้างได้ยินเหมือนกัน สำหรับฟังหูเดียว | 左右声音相同，适合单耳收听。 | 左右同じ音。片耳で聞くときに。 | 양쪽이 같은 소리. 한쪽 귀로 들을 때. | Hai bên giống nhau, để nghe một tai. | Kedua sisi sama, untuk mendengar satu telinga. | Beide Seiten gleich, für ein Ohr. | Les deux côtés identiques, pour une seule oreille. | Ambos lados iguales, para un solo oído. | Os dois lados iguais, para um ouvido só. | Оба канала одинаковы, для одного уха.
p_flat | Flat | เรียบ | 平直 | フラット | 플랫 | Phẳng | Datar | Linear | Neutre | Plano | Plano | Ровно
p_bassBoost | Bass boost | เพิ่มเสียงทุ้ม | 低音增强 | 低音強調 | 저음 강조 | Tăng âm trầm | Bas kuat | Mehr Bass | Graves renforcés | Más graves | Mais graves | Больше низких
p_deepBass | Deep bass | ทุ้มลึก | 深沉低音 | 重低音 | 딥 베이스 | Trầm sâu | Bas dalam | Tiefbass | Graves profonds | Graves profundos | Graves profundos | Глубокий бас
p_bassCut | Less bass | ลดเสียงทุ้ม | 减弱低音 | 低音を抑える | 저음 줄이기 | Giảm âm trầm | Kurangi bas | Weniger Bass | Moins de graves | Menos graves | Menos graves | Меньше низких
p_trebleBoost | Treble boost | เพิ่มเสียงแหลม | 高音增强 | 高音強調 | 고음 강조 | Tăng âm bổng | Trebel kuat | Mehr Höhen | Aigus renforcés | Más agudos | Mais agudos | Больше высоких
p_trebleCut | Less treble | ลดเสียงแหลม | 减弱高音 | 高音を抑える | 고음 줄이기 | Giảm âm bổng | Kurangi trebel | Weniger Höhen | Moins d'aigus | Menos agudos | Menos agudos | Меньше высоких
p_vocal | Vocals | เน้นเสียงร้อง | 人声 | ボーカル | 보컬 | Giọng hát | Vokal | Gesang | Voix | Voces | Vocais | Вокал
p_loudness | Quiet listening | ฟังเบาๆ | 低音量聆听 | 小音量向け | 작은 음량용 | Nghe nhỏ | Volume pelan | Leises Hören | Écoute à bas volume | Volumen bajo | Volume baixo | Тихое прослушивание
p_pop | Pop | ป๊อป | 流行 | ポップ | 팝 | Pop | Pop | Pop | Pop | Pop | Pop | Поп
p_rock | Rock | ร็อก | 摇滚 | ロック | 록 | Rock | Rock | Rock | Rock | Rock | Rock | Рок
p_metal | Metal | เมทัล | 金属 | メタル | 메탈 | Metal | Metal | Metal | Metal | Metal | Metal | Метал
p_jazz | Jazz | แจ๊ส | 爵士 | ジャズ | 재즈 | Jazz | Jazz | Jazz | Jazz | Jazz | Jazz | Джаз
p_classical | Classical | คลาสสิก | 古典 | クラシック | 클래식 | Cổ điển | Klasik | Klassik | Classique | Clásica | Clássica | Классика
p_electronic | Electronic | อิเล็กทรอนิกส์ | 电子 | エレクトロニック | 일렉트로닉 | Điện tử | Elektronik | Elektronisch | Électronique | Electrónica | Eletrônica | Электроника
p_hiphop | Hip-hop | ฮิปฮอป | 嘻哈 | ヒップホップ | 힙합 | Hip-hop | Hip-hop | Hip-Hop | Hip-hop | Hip-hop | Hip-hop | Хип-хоп
p_acoustic | Acoustic | อะคูสติก | 原声 | アコースティック | 어쿠스틱 | Mộc | Akustik | Akustisch | Acoustique | Acústica | Acústica | Акустика
p_lukthung | Luk thung | ลูกทุ่ง หมอลำ | 泰国乡村 | ルークトゥン | 룩퉁 | Luk thung | Luk thung | Luk Thung | Luk thung | Luk thung | Luk thung | Люктхунг
p_live | Live | แสดงสด | 现场 | ライブ | 라이브 | Trực tiếp | Konser | Live | Concert | En vivo | Ao vivo | Концерт
p_movie | Film | ภาพยนตร์ | 电影 | 映画 | 영화 | Phim | Film | Film | Film | Cine | Filme | Кино
p_speech | Speech | เสียงพูด | 语音 | 話し声 | 음성 | Lời nói | Ucapan | Sprache | Parole | Voz hablada | Fala | Речь
p_headphones | Headphones | หูฟัง | 耳机 | ヘッドホン | 헤드폰 | Tai nghe | Headphone | Kopfhörer | Casque | Auriculares | Fones de ouvido | Наушники
p_laptop | Laptop speakers | ลำโพงโน้ตบุ๊ก | 笔记本扬声器 | ノートPCスピーカー | 노트북 스피커 | Loa laptop | Speaker laptop | Laptop-Lautsprecher | Haut-parleurs de portable | Altavoces de portátil | Alto-falantes de notebook | Динамики ноутбука
# Settings
appearance | Appearance | หน้าตา | 外观 | 外観 | 모양 | Giao diện | Tampilan | Darstellung | Apparence | Apariencia | Aparência | Внешний вид
theme | Theme | ธีม | 主题 | テーマ | 테마 | Chủ đề | Tema | Design | Thème | Tema | Tema | Тема
themeSystem | System | ตามระบบ | 跟随系统 | システム | 시스템 | Hệ thống | Sistem | System | Système | Sistema | Sistema | Системная
themeLight | Light | สว่าง | 浅色 | ライト | 밝게 | Sáng | Terang | Hell | Clair | Claro | Claro | Светлая
themeDark | Dark | มืด | 深色 | ダーク | 어둡게 | Tối | Gelap | Dunkel | Sombre | Oscuro | Escuro | Тёмная
language | Language | ภาษา | 语言 | 言語 | 언어 | Ngôn ngữ | Bahasa | Sprache | Langue | Idioma | Idioma | Язык
languageSystem | Same as system | ตามระบบ | 跟随系统 | システムと同じ | 시스템과 동일 | Theo hệ thống | Sama dengan sistem | Wie das System | Comme le système | Igual que el sistema | Igual ao sistema | Как в системе
defaultApp | Default player | โปรแกรมเล่นหลัก | 默认播放器 | 既定のプレーヤー | 기본 플레이어 | Trình phát mặc định | Pemutar bawaan | Standard-Player | Lecteur par défaut | Reproductor predeterminado | Player padrão | Плеер по умолчанию
defaultWindows | Windows opens its settings, where you confirm IngUn Media for each type of file. | Windows จะเปิดหน้าการตั้งค่า ให้คุณยืนยันเลือก IngUn Media สำหรับไฟล์แต่ละชนิด | Windows 会打开设置，请在其中为各类文件确认 IngUn Media。 | Windows の設定が開くので、ファイルの種類ごとに IngUn Media を選んでください。 | Windows 설정이 열리면 파일 형식마다 IngUn Media를 선택하세요. | Windows sẽ mở phần cài đặt để bạn xác nhận IngUn Media cho từng loại tệp. | Windows membuka setelannya, tempat Anda memilih IngUn Media untuk tiap jenis file. | Windows öffnet die Einstellungen, dort bestätigst du IngUn Media je Dateityp. | Windows ouvre ses paramètres, où vous confirmez IngUn Media pour chaque type de fichier. | Windows abre su configuración, donde confirmas IngUn Media para cada tipo de archivo. | O Windows abre as configurações, onde você confirma o IngUn Media para cada tipo de arquivo. | Windows откроет параметры, где нужно подтвердить IngUn Media для каждого типа файлов.
defaultMac | Files of this kind will open with IngUn Media when you double-click them. | ไฟล์ประเภทนี้จะเปิดด้วย IngUn Media เมื่อดับเบิลคลิก | 双击此类文件时将用 IngUn Media 打开。 | この種類のファイルをダブルクリックすると IngUn Media で開きます。 | 이 종류의 파일을 두 번 클릭하면 IngUn Media로 열립니다. | Tệp loại này sẽ mở bằng IngUn Media khi nhấp đúp. | File jenis ini akan terbuka dengan IngUn Media saat diklik ganda. | Dateien dieser Art öffnen sich beim Doppelklick mit IngUn Media. | Ces fichiers s'ouvriront avec IngUn Media au double-clic. | Estos archivos se abrirán con IngUn Media al hacer doble clic. | Esses arquivos abrirão no IngUn Media com um clique duplo. | Файлы этого типа будут открываться в IngUn Media по двойному щелчку.
defaultAndroid | Android shows a list of apps: choose IngUn Media, then "Always". | Android จะแสดงรายชื่อแอป ให้เลือก IngUn Media แล้วกด "เสมอ" | Android 会显示应用列表：选择 IngUn Media，再点“始终”。 | アプリの一覧で IngUn Media を選び、「常時」を押してください。 | 앱 목록에서 IngUn Media를 고른 뒤 "항상"을 누르세요. | Android hiện danh sách ứng dụng: chọn IngUn Media rồi "Luôn chọn". | Android menampilkan daftar aplikasi: pilih IngUn Media, lalu "Selalu". | Android zeigt eine App-Liste: IngUn Media wählen, dann „Immer“. | Android affiche une liste : choisissez IngUn Media, puis « Toujours ». | Android muestra una lista: elige IngUn Media y luego «Siempre». | O Android mostra uma lista: escolha IngUn Media e depois "Sempre". | Android покажет список: выберите IngUn Media, затем «Всегда».
makeDefault | Set as default | ตั้งเป็นโปรแกรมหลัก | 设为默认 | 既定にする | 기본값으로 설정 | Đặt làm mặc định | Jadikan bawaan | Als Standard festlegen | Définir par défaut | Establecer como predeterminado | Definir como padrão | Сделать по умолчанию
isDefault | IngUn Media is the default | IngUn Media เป็นโปรแกรมหลักอยู่ | IngUn Media 是默认播放器 | IngUn Media が既定です | IngUn Media가 기본값입니다 | IngUn Media là mặc định | IngUn Media adalah bawaan | IngUn Media ist Standard | IngUn Media est par défaut | IngUn Media es el predeterminado | IngUn Media é o padrão | IngUn Media по умолчанию
defaultFailed | The system did not accept this. | ระบบไม่ยอมรับการตั้งค่านี้ | 系统未接受此设置。 | システムに拒否されました。 | 시스템이 받아들이지 않았습니다. | Hệ thống không chấp nhận. | Sistem tidak menerima ini. | Das System hat das nicht angenommen. | Le système a refusé. | El sistema no lo aceptó. | O sistema não aceitou. | Система не приняла это.
playback | Playback | การเล่น | 播放 | 再生 | 재생 | Phát lại | Pemutaran | Wiedergabe | Lecture | Reproducción | Reprodução | Воспроизведение
resume | Continue where I stopped | เล่นต่อจากที่ค้างไว้ | 从上次停止处继续 | 続きから再生 | 멈춘 곳부터 이어보기 | Tiếp tục từ chỗ dừng | Lanjutkan dari posisi terakhir | Dort weiter, wo ich aufgehört habe | Reprendre où j'en étais | Seguir donde lo dejé | Continuar de onde parei | Продолжать с места остановки
resumeInfo | For anything longer than 8 minutes. | สำหรับไฟล์ที่ยาวเกิน 8 นาที | 适用于超过 8 分钟的内容。 | 8分より長いものが対象です。 | 8분보다 긴 항목에 적용됩니다. | Cho những gì dài hơn 8 phút. | Untuk apa pun yang lebih dari 8 menit. | Für alles über 8 Minuten. | Pour tout ce qui dépasse 8 minutes. | Para todo lo que dure más de 8 minutos. | Para tudo com mais de 8 minutos. | Для всего длиннее 8 минут.
hardware | Use the graphics card for video | ใช้การ์ดจอช่วยเล่นวิดีโอ | 用显卡解码视频 | 映像にグラフィックスを使う | 동영상에 그래픽 카드 사용 | Dùng card đồ họa cho video | Gunakan kartu grafis untuk video | Videos über die Grafikkarte | Utiliser la carte graphique | Usar la tarjeta gráfica para vídeo | Usar a placa de vídeo | Видео через видеокарту
hardwareInfo | Saves power. Switch it off if videos look wrong; takes effect at the next start. | ประหยัดพลังงาน ปิดหากภาพผิดปกติ มีผลเมื่อเปิดโปรแกรมครั้งถัดไป | 更省电。画面异常时可关闭，下次启动生效。 | 省電力です。映像が乱れるときはオフに。次回起動時に反映されます。 | 전력을 아낍니다. 화면이 이상하면 끄세요. 다음 실행부터 적용됩니다. | Tiết kiệm điện. Tắt nếu hình bị lỗi; có hiệu lực ở lần mở sau. | Hemat daya. Matikan jika gambar aneh; berlaku saat dibuka lagi. | Spart Strom. Bei Bildfehlern ausschalten; gilt ab dem nächsten Start. | Économise l'énergie. À désactiver si l'image est abîmée ; effectif au prochain démarrage. | Ahorra energía. Desactívalo si la imagen falla; se aplica al reiniciar la app. | Economiza energia. Desligue se a imagem falhar; vale na próxima abertura. | Экономит энергию. Отключите при сбоях изображения; действует со следующего запуска.
videoInBackground | Keep the sound of videos in the background | เล่นเสียงวิดีโอต่อเมื่ออยู่เบื้องหลัง | 后台继续播放视频声音 | バックグラウンドで動画の音声を続ける | 백그라운드에서 동영상 소리 유지 | Tiếp tục tiếng video khi chạy nền | Lanjutkan suara video di latar belakang | Videoton im Hintergrund weiterspielen | Garder le son des vidéos en arrière-plan | Mantener el sonido del vídeo en segundo plano | Manter o som dos vídeos em segundo plano | Звук видео в фоне
folders | Library folders | โฟลเดอร์ของคลังสื่อ | 媒体库文件夹 | ライブラリのフォルダー | 보관함 폴더 | Thư mục thư viện | Folder pustaka | Ordner der Mediathek | Dossiers de la bibliothèque | Carpetas de la biblioteca | Pastas da biblioteca | Папки медиатеки
privacy | Privacy | ความเป็นส่วนตัว | 隐私 | プライバシー | 개인정보 | Riêng tư | Privasi | Datenschutz | Confidentialité | Privacidad | Privacidade | Конфиденциальность
historyInfo | Your history stays on this device. | ประวัติการเล่นเก็บไว้ในเครื่องนี้เท่านั้น | 播放记录只保存在本设备。 | 履歴はこの端末にのみ保存されます。 | 기록은 이 기기에만 저장됩니다. | Lịch sử chỉ lưu trên thiết bị này. | Riwayat hanya ada di perangkat ini. | Dein Verlauf bleibt auf diesem Gerät. | Votre historique reste sur cet appareil. | Tu historial no sale de este dispositivo. | Seu histórico fica neste aparelho. | История хранится только на этом устройстве.
clearHistory | Clear history | ล้างประวัติ | 清除记录 | 履歴を消去 | 기록 지우기 | Xóa lịch sử | Hapus riwayat | Verlauf löschen | Effacer l'historique | Borrar historial | Limpar histórico | Очистить историю
shortcuts | Keyboard shortcuts | ปุ่มลัด | 键盘快捷键 | キーボードショートカット | 단축키 | Phím tắt | Pintasan keyboard | Tastenkürzel | Raccourcis clavier | Atajos de teclado | Atalhos de teclado | Горячие клавиши
about | About | เกี่ยวกับ | 关于 | このアプリについて | 정보 | Giới thiệu | Tentang | Über | À propos | Acerca de | Sobre | О программе
licenses | Licenses | สัญญาอนุญาต | 许可证 | ライセンス | 라이선스 | Giấy phép | Lisensi | Lizenzen | Licences | Licencias | Licenças | Лицензии
retry | Try again | ลองอีกครั้ง | 重试 | 再試行 | 다시 시도 | Thử lại | Coba lagi | Erneut versuchen | Réessayer | Reintentar | Tentar de novo | Повторить
cancelled | Cancelled | ยกเลิกแล้ว | 已取消 | キャンセルしました | 취소됨 | Đã hủy | Dibatalkan | Abgebrochen | Annulé | Cancelado | Cancelado | Отменено
''';
