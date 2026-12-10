--[[
    ================================================================================
    SURVIVE THE APOCALYPSE - LANGUAGE ENGINE (6 languages)
    Module : core/lang.lua
    Languages: English, Indonesia, Thailand, Vietnam, Russia, China
    Keys are the English UI strings. Missing translations fall back to English.
    ================================================================================
]]

local Hub = ... or _G.STA_MasterHub or {}
_G.STA_MasterHub = Hub

local Config = Hub.Config or {}

local Lang = {}

Lang.Order = { "en", "id", "th", "vi", "ru", "zh" }
Lang.Names = {
    en = "English",
    id = "Indonesia",
    th = "ไทย · Thailand",
    vi = "Tiếng Việt · Vietnam",
    ru = "Русский · Russia",
    zh = "中文 · China",
}
-- column index inside each dictionary row (English is the key itself)
local COL = { id = 1, th = 2, vi = 3, ru = 4, zh = 5 }

local DICT = {
    ["Dashboard"] = { "Dasbor", "แดชบอร์ด", "Bảng điều khiển", "Панель", "仪表盘" },
    ["Auto Farm"] = { "Auto Farm", "ออโต้ฟาร์ม", "Auto Farm", "Автофарм", "自动刷怪" },
    ["Combat"] = { "Tempur", "การต่อสู้", "Chiến đấu", "Бой", "战斗" },
    ["Abilities"] = { "Kemampuan", "สกิล", "Kỹ năng", "Способности", "技能" },
    ["Looting"] = { "Looting", "เก็บของ", "Nhặt đồ", "Лут", "拾取" },
    ["Base & Craft"] = { "Base & Craft", "ฐานและคราฟต์", "Căn cứ & chế tạo", "База и крафт", "基地与制作" },
    ["Visuals"] = { "Visual", "ภาพ", "Hiển thị", "Визуал", "视觉" },
    ["Teleport"] = { "Teleport", "เทเลพอร์ต", "Dịch chuyển", "Телепорт", "传送" },
    ["Language"] = { "Bahasa", "ภาษา", "Ngôn ngữ", "Язык", "语言" },
    ["Switch Language"] = { "Ganti Bahasa", "เปลี่ยนภาษา", "Đổi ngôn ngữ", "Сменить язык", "切换语言" },
    ["Choose the interface language. Your choice is saved automatically."] = { "Pilih bahasa antarmuka. Pilihanmu tersimpan otomatis.", "เลือกภาษาของหน้าจอ ระบบจะบันทึกให้อัตโนมัติ", "Chọn ngôn ngữ giao diện. Lựa chọn được lưu tự động.", "Выберите язык интерфейса. Выбор сохраняется автоматически.", "选择界面语言，选择会自动保存。" },
    ["Language changed to %s"] = { "Bahasa diubah ke %s", "เปลี่ยนภาษาเป็น %s แล้ว", "Đã đổi ngôn ngữ sang %s", "Язык изменён на %s", "语言已切换为 %s" },
    ["Settings file: %s"] = { "File pengaturan: %s", "ไฟล์การตั้งค่า: %s", "Tệp cài đặt: %s", "Файл настроек: %s", "设置文件：%s" },
    ["RUN"] = { "JALAN", "เริ่ม", "CHẠY", "ПУСК", "执行" },
    ["Enter text..."] = { "Ketik teks...", "พิมพ์ข้อความ...", "Nhập văn bản...", "Введите текст...", "输入文字..." },
    ["Loading..."] = { "Memuat...", "กำลังโหลด...", "Đang tải...", "Загрузка...", "加载中..." },
    ["None"] = { "Tidak ada", "ไม่มี", "Không", "Нет", "无" },
    ["Night"] = { "Malam", "กลางคืน", "Đêm", "Ночь", "夜晚" },
    ["Day"] = { "Siang", "กลางวัน", "Ngày", "День", "白天" },
    ["Blood Moon"] = { "Bulan Darah", "จันทร์เลือด", "Trăng máu", "Кровавая луна", "血月" },
    ["Blizzard"] = { "Badai Salju", "พายุหิมะ", "Bão tuyết", "Метель", "暴风雪" },
    ["Day: %s | Phase: %s | Mobs: %d | Timer: %ds"] = { "Hari: %s | Fase: %s | Mob: %d | Timer: %dd", "วัน: %s | ช่วง: %s | มอนสเตอร์: %d | เวลา: %d วิ", "Ngày: %s | Pha: %s | Quái: %d | Đếm ngược: %ds", "День: %s | Фаза: %s | Мобы: %d | Таймер: %d с", "天数：%s | 阶段：%s | 怪物：%d | 倒计时：%d 秒" },
    ["Generator: Lv.%d (Fuel: %d%%) | Scrap: %d | Batteries: %d | Hearts: %d"] = { "Generator: Lv.%d (BBM: %d%%) | Scrap: %d | Baterai: %d | Hati: %d", "เครื่องปั่นไฟ: Lv.%d (เชื้อเพลิง: %d%%) | เศษเหล็ก: %d | แบตเตอรี่: %d | หัวใจ: %d", "Máy phát: Lv.%d (Nhiên liệu: %d%%) | Phế liệu: %d | Pin: %d | Tim: %d", "Генератор: Ур.%d (Топливо: %d%%) | Лом: %d | Батареи: %d | Сердца: %d", "发电机：Lv.%d（燃料：%d%%）| 废料：%d | 电池：%d | 心脏：%d" },
    ["Class: %s (Lv.%d) | Sack: [T%d] %d/%d | Gems: %d | Skulls: %d"] = { "Kelas: %s (Lv.%d) | Karung: [T%d] %d/%d | Permata: %d | Tengkorak: %d", "คลาส: %s (Lv.%d) | ถุง: [T%d] %d/%d | อัญมณี: %d | กะโหลก: %d", "Lớp: %s (Lv.%d) | Túi: [T%d] %d/%d | Ngọc: %d | Sọ: %d", "Класс: %s (Ур.%d) | Мешок: [T%d] %d/%d | Самоцветы: %d | Черепа: %d", "职业：%s（Lv.%d）| 袋子：[T%d] %d/%d | 宝石：%d | 头骨：%d" },
    ["Nearest"] = { "Terdekat", "ใกล้สุด", "Gần nhất", "Ближайший", "最近" },
    ["LowestHP"] = { "HP Terendah", "HP ต่ำสุด", "HP thấp nhất", "Наименьшее HP", "最低生命" },
    ["HighestHP"] = { "HP Tertinggi", "HP สูงสุด", "HP cao nhất", "Наибольшее HP", "最高生命" },
    ["SpecialsFirst"] = { "Spesial Dulu", "ตัวพิเศษก่อน", "Đặc biệt trước", "Сначала особые", "特殊优先" },
    ["Smart"] = { "Cerdas", "อัจฉริยะ", "Thông minh", "Умный", "智能" },
    ["All"] = { "Semua", "ทั้งหมด", "Tất cả", "Все", "全部" },
    ["Auto"] = { "Otomatis", "อัตโนมัติ", "Tự động", "Авто", "自动" },
    ["Closest"] = { "Terdekat", "ใกล้สุด", "Gần nhất", "Ближайший", "最近" },
    ["Strongest"] = { "Terkuat", "แข็งแกร่งสุด", "Mạnh nhất", "Сильнейший", "最强" },
    ["Weakest"] = { "Terlemah", "อ่อนแอสุด", "Yếu nhất", "Слабейший", "最弱" },
    ["Fastest"] = { "Tercepat", "เร็วสุด", "Nhanh nhất", "Быстрейший", "最快" },
    ["Tier 1 (10 Slots)"] = { "Tier 1 (10 Slot)", "เทียร์ 1 (10 ช่อง)", "Cấp 1 (10 ô)", "Ур. 1 (10 слотов)", "1 级（10 格）" },
    ["Tier 2 (20 Slots)"] = { "Tier 2 (20 Slot)", "เทียร์ 2 (20 ช่อง)", "Cấp 2 (20 ô)", "Ур. 2 (20 слотов)", "2 级（20 格）" },
    ["Tier 3 (30 Slots)"] = { "Tier 3 (30 Slot)", "เทียร์ 3 (30 ช่อง)", "Cấp 3 (30 ô)", "Ур. 3 (30 слотов)", "3 级（30 格）" },
    ["Saved settings to %s"] = { "Pengaturan disimpan ke %s", "บันทึกการตั้งค่าไปที่ %s แล้ว", "Đã lưu cài đặt vào %s", "Настройки сохранены в %s", "设置已保存到 %s" },
    ["Loaded settings from %s"] = { "Pengaturan dimuat dari %s", "โหลดการตั้งค่าจาก %s แล้ว", "Đã tải cài đặt từ %s", "Настройки загружены из %s", "已从 %s 加载设置" },
    ["Executor does not support writefile"] = { "Executor tidak mendukung writefile", "Executor ไม่รองรับ writefile", "Executor không hỗ trợ writefile", "Executor не поддерживает writefile", "执行器不支持 writefile" },
    ["Executor does not support readfile"] = { "Executor tidak mendukung readfile", "Executor ไม่รองรับ readfile", "Executor không hỗ trợ readfile", "Executor не поддерживает readfile", "执行器不支持 readfile" },
    ["JSON Encode failed"] = { "Encode JSON gagal", "เข้ารหัส JSON ไม่สำเร็จ", "Mã hóa JSON thất bại", "Ошибка кодирования JSON", "JSON 编码失败" },
    ["No saved file (%s) found"] = { "File tersimpan (%s) tidak ditemukan", "ไม่พบไฟล์ที่บันทึกไว้ (%s)", "Không tìm thấy tệp đã lưu (%s)", "Сохранённый файл (%s) не найден", "未找到已保存的文件（%s）" },
    ["Failed to read %s"] = { "Gagal membaca %s", "อ่าน %s ไม่สำเร็จ", "Không đọc được %s", "Не удалось прочитать %s", "读取 %s 失败" },
    ["Invalid JSON format in %s"] = { "Format JSON tidak valid di %s", "รูปแบบ JSON ใน %s ไม่ถูกต้อง", "Định dạng JSON không hợp lệ trong %s", "Неверный формат JSON в %s", "%s 中的 JSON 格式无效" },
    ["Recalled all Necromancer summons!"] = { "Semua panggilan Necromancer ditarik kembali!", "เรียกสัตว์อัญเชิญของ Necromancer กลับทั้งหมดแล้ว!", "Đã thu hồi mọi vật triệu hồi của Necromancer!", "Все призванные Necromancer отозваны!", "已召回所有 Necromancer 召唤物！" },
    ["Requested Workbench Upgrade!"] = { "Upgrade Meja Kerja diminta!", "ส่งคำขออัปเกรดโต๊ะคราฟต์แล้ว!", "Đã yêu cầu nâng cấp bàn chế tạo!", "Запрошено улучшение верстака!", "已请求升级工作台！" },
    ["Successfully crafted: %s"] = { "Berhasil membuat: %s", "คราฟต์สำเร็จ: %s", "Đã chế tạo thành công: %s", "Успешно создано: %s", "制作成功：%s" },
    ["Could not craft %s (check Level & Resources)"] = { "Tidak bisa membuat %s (cek Level & Sumber Daya)", "คราฟต์ %s ไม่ได้ (ตรวจสอบเลเวลและทรัพยากร)", "Không thể chế tạo %s (kiểm tra cấp & tài nguyên)", "Не удалось создать %s (проверьте уровень и ресурсы)", "无法制作 %s（请检查等级与资源）" },
    ["Set Max Ammo Cap: %s"] = { "Batas amunisi maksimum diatur: %s", "ตั้งเพดานกระสุนสูงสุด: %s", "Đã đặt giới hạn đạn tối đa: %s", "Макс. запас патронов: %s", "已设置弹药上限：%s" },
    ["Invalid number! Resetting to default: 10000."] = { "Angka tidak valid! Dikembalikan ke default: 10000.", "ตัวเลขไม่ถูกต้อง! รีเซ็ตเป็นค่าเริ่มต้น: 10000", "Số không hợp lệ! Đặt lại mặc định: 10000.", "Неверное число! Сброс на значение по умолчанию: 10000.", "数字无效！已重置为默认值：10000。" },
    ["TeleportHomeVoid system is not ready!"] = { "Sistem TeleportHomeVoid belum siap!", "ระบบ TeleportHomeVoid ยังไม่พร้อม!", "Hệ thống TeleportHomeVoid chưa sẵn sàng!", "Система TeleportHomeVoid ещё не готова!", "TeleportHomeVoid 系统尚未就绪！" },
    ["PRISM HUB Loaded! Settings: %s"] = { "PRISM HUB dimuat! Pengaturan: %s", "โหลด PRISM HUB แล้ว! การตั้งค่า: %s", "Đã tải PRISM HUB! Cài đặt: %s", "PRISM HUB загружен! Настройки: %s", "PRISM HUB 已加载！设置：%s" },
    ["Stand near an Ammo Crate in your base to craft ammo!"] = { "Berdirilah dekat Ammo Crate di base untuk membuat amunisi!", "ยืนใกล้กล่องกระสุนในฐานเพื่อคราฟต์กระสุน!", "Hãy đứng gần Ammo Crate trong căn cứ để chế đạn!", "Встаньте рядом с ящиком патронов на базе, чтобы создать патроны!", "请站在基地的弹药箱附近来制作弹药！" },
    ["Not enough Scrap (%s/%s)!"] = { "Scrap tidak cukup (%s/%s)!", "เศษเหล็กไม่พอ (%s/%s)!", "Không đủ phế liệu (%s/%s)!", "Не хватает лома (%s/%s)!", "废料不足（%s/%s）！" },
    ["Crafted %s ammo (+%s)!"] = { "Amunisi %s dibuat (+%s)!", "คราฟต์กระสุน %s แล้ว (+%s)!", "Đã chế đạn %s (+%s)!", "Создано патронов %s (+%s)!", "已制作 %s 弹药（+%s）！" },
    ["Could not craft more %s ammo (Scrap: %s)!"] = { "Tidak bisa membuat lagi amunisi %s (Scrap: %s)!", "คราฟต์กระสุน %s เพิ่มไม่ได้ (เศษเหล็ก: %s)!", "Không thể chế thêm đạn %s (phế liệu: %s)!", "Не удалось создать больше патронов %s (лом: %s)!", "无法再制作 %s 弹药（废料：%s）！" },
    ["Out of Scrap (%s/%s), Auto Craft Ammo paused!"] = { "Scrap habis (%s/%s), Auto Craft Amunisi dijeda!", "เศษเหล็กหมด (%s/%s) พักการคราฟต์กระสุนอัตโนมัติ!", "Hết phế liệu (%s/%s), tạm dừng tự chế đạn!", "Лом закончился (%s/%s), автокрафт патронов приостановлен!", "废料耗尽（%s/%s），自动制作弹药已暂停！" },
    ["Out of Scrap (%s/%s), Auto Craft Ammo stopped!"] = { "Scrap habis (%s/%s), Auto Craft Amunisi dihentikan!", "เศษเหล็กหมด (%s/%s) หยุดคราฟต์กระสุนอัตโนมัติแล้ว!", "Hết phế liệu (%s/%s), đã dừng tự chế đạn!", "Лом закончился (%s/%s), автокрафт патронов остановлен!", "废料耗尽（%s/%s），自动制作弹药已停止！" },
    ["%s ammo did not increase (Scrap: %s) - crafting stopped until more Scrap / return near the Ammo Crate!"] = { "Amunisi %s tidak bertambah (Scrap: %s) - pembuatan dihentikan sampai ada Scrap lagi / kembali dekat Ammo Crate!", "กระสุน %s ไม่เพิ่ม (เศษเหล็ก: %s) - หยุดคราฟต์จนกว่าจะมีเศษเหล็กเพิ่ม / กลับมาใกล้กล่องกระสุน!", "Đạn %s không tăng thêm (phế liệu: %s) - dừng chế cho tới khi có thêm phế liệu / lại gần Ammo Crate!", "Патроны %s не прибавились (лом: %s) - крафт остановлен до появления лома / возвращения к ящику патронов!", "%s 弹药没有增加（废料：%s）- 已停止制作，直到有更多废料 / 回到弹药箱附近！" },
    ["Not enough Scrap (%s/%s) to craft ammo!"] = { "Scrap tidak cukup (%s/%s) untuk membuat amunisi!", "เศษเหล็กไม่พอ (%s/%s) สำหรับคราฟต์กระสุน!", "Không đủ phế liệu (%s/%s) để chế đạn!", "Не хватает лома (%s/%s) для создания патронов!", "废料不足（%s/%s），无法制作弹药！" },
    ["FogTouched remote not found!"] = { "Remote FogTouched tidak ditemukan!", "ไม่พบ remote FogTouched!", "Không tìm thấy remote FogTouched!", "Remote FogTouched не найден!", "未找到 FogTouched remote！" },
    ["Slowly falling off the map back to Base (Anti-Cheat Bypass)..."] = { "Jatuh perlahan keluar peta kembali ke Base (Hindari Anti-Cheat)...", "กำลังค่อย ๆ ตกนอกแมพเพื่อกลับฐาน (เลี่ยง Anti-Cheat)...", "Đang rơi từ từ khỏi bản đồ để về căn cứ (né Anti-Cheat)...", "Медленно падаем за карту, чтобы вернуться на базу (обход античита)...", "正在缓缓坠出地图返回基地（规避反作弊）..." },
    ["Safely returned to Base!"] = { "Berhasil kembali ke Base dengan aman!", "กลับฐานอย่างปลอดภัยแล้ว!", "Đã về căn cứ an toàn!", "Благополучно вернулись на базу!", "已安全返回基地！" },
    ["Auto voted YES for Hardcore Mode!"] = { "Otomatis memilih YA untuk Mode Hardcore!", "โหวต YES ให้โหมดฮาร์ดคอร์อัตโนมัติแล้ว!", "Đã tự động bình chọn CÓ cho chế độ Hardcore!", "Автоголос «ДА» за режим Hardcore!", "已自动为硬核模式投“是”！" },
    ["Auto consumed %s (Hunger: %d%%)"] = { "Otomatis memakan %s (Lapar: %d%%)", "กิน %s อัตโนมัติ (ความหิว: %d%%)", "Đã tự ăn %s (đói: %d%%)", "Автоматически съедено: %s (голод: %d%%)", "自动食用 %s（饥饿：%d%%）" },
    ["Deployed Time Machine! (+1x Day Multiplier)"] = { "Time Machine dipasang! (+1x Pengali Hari)", "วางไทม์แมชชีนแล้ว! (+1x ตัวคูณวัน)", "Đã đặt Time Machine! (+1x hệ số ngày)", "Time Machine установлена! (+1x к множителю дней)", "已部署时光机！（+1 倍天数加速）" },
    ["Deployed Great Bed! (+1x Day Multiplier)"] = { "Great Bed dipasang! (+1x Pengali Hari)", "วาง Great Bed แล้ว! (+1x ตัวคูณวัน)", "Đã đặt Great Bed! (+1x hệ số ngày)", "Great Bed установлена! (+1x к множителю дней)", "已部署高级大床！（+1 倍天数加速）" },
    ["Deployed Good Bed! (+1x Day Multiplier)"] = { "Good Bed dipasang! (+1x Pengali Hari)", "วาง Good Bed แล้ว! (+1x ตัวคูณวัน)", "Đã đặt Good Bed! (+1x hệ số ngày)", "Good Bed установлена! (+1x к множителю дней)", "已部署普通大床！（+1 倍天数加速）" },
    ["Emergency Recall activated! Escaped lethal threat back to base."] = { "Recall Darurat aktif! Lolos dari ancaman mematikan kembali ke base.", "เปิดใช้การเรียกกลับฉุกเฉิน! หนีภัยร้ายแรงกลับฐานแล้ว", "Đã kích hoạt triệu hồi khẩn cấp! Thoát khỏi nguy hiểm chết người về căn cứ.", "Экстренный возврат активирован! Смертельная угроза позади, вы на базе.", "已触发紧急回城！已逃离致命威胁并返回基地。" },
    ["Night protocol: Recalled back to base for defense."] = { "Protokol malam: Kembali ke base untuk bertahan.", "โปรโตคอลกลางคืน: กลับฐานเพื่อป้องกัน", "Giao thức ban đêm: đã về căn cứ để phòng thủ.", "Ночной протокол: возврат на базу для обороны.", "夜间协议：已返回基地进行防守。" },
    ["Endless Night Event detected (Eternal Night)! Endless Night Loot enabled automatically."] = { "Event Endless Night terdeteksi (Eternal Night)! Loot Endless Night diaktifkan otomatis.", "ตรวจพบอีเวนต์ Endless Night (Eternal Night)! เปิดการเก็บของ Endless Night อัตโนมัติ", "Phát hiện sự kiện Endless Night (Eternal Night)! Tự động bật Endless Night Loot.", "Обнаружено событие Endless Night (Eternal Night)! Лут Endless Night включён автоматически.", "检测到无尽之夜活动（Eternal Night）！已自动开启无尽之夜拾取。" },
    ["Back to normal mode! Endless Night Loot disabled."] = { "Kembali ke mode normal! Loot Endless Night dinonaktifkan.", "กลับสู่โหมดปกติ! ปิดการเก็บของ Endless Night แล้ว", "Đã về chế độ thường! Tắt Endless Night Loot.", "Обычный режим! Лут Endless Night отключён.", "已回到普通模式！无尽之夜拾取已关闭。" },
    ["Quickdraw skill unstuck automatically!"] = { "Skill Quickdraw berhasil dilepas dari macet otomatis!", "แก้สกิล Quickdraw ที่ค้างอัตโนมัติสำเร็จ!", "Đã tự động gỡ kẹt kỹ năng Quickdraw!", "Навык Quickdraw автоматически разблокирован!", "已自动解除 Quickdraw 技能卡死！" },
    ["Telemetry"] = { "Telemetri", "ข้อมูลสด", "Thông số", "Телеметрия", "实时数据" },
    ["Live Game & Player Telemetry"] = { "Data Game & Pemain Langsung", "ข้อมูลเกมและผู้เล่นแบบเรียลไทม์", "Thông số trực tiếp của game & người chơi", "Данные игры и игрока в реальном времени", "实时游戏与玩家数据" },
    ["Security"] = { "Keamanan", "ความปลอดภัย", "Bảo mật", "Защита", "安全" },
    ["Knightmare Anti-Cheat & Security Guard"] = { "Anti-Cheat Knightmare & Penjaga Keamanan", "Knightmare Anti-Cheat และระบบป้องกัน", "Knightmare Anti-Cheat & bảo vệ an toàn", "Knightmare Anti-Cheat и защита", "Knightmare 反作弊与安全防护" },
    ["Auto-Answer Anti-Cheat Ping (KM_PING_PLAYER_EVENT)"] = { "Jawab Ping Anti-Cheat Otomatis (KM_PING_PLAYER_EVENT)", "ตอบ Ping ของ Anti-Cheat อัตโนมัติ (KM_PING_PLAYER_EVENT)", "Tự động trả lời Ping Anti-Cheat (KM_PING_PLAYER_EVENT)", "Автоответ на пинг античита (KM_PING_PLAYER_EVENT)", "自动应答反作弊 Ping (KM_PING_PLAYER_EVENT)" },
    ["Disable Anti-Cheat Debug Telemetry UI"] = { "Nonaktifkan UI Telemetri Debug Anti-Cheat", "ปิด UI ข้อมูลดีบักของ Anti-Cheat", "Tắt giao diện debug của Anti-Cheat", "Отключить отладочный интерфейс античита", "关闭反作弊调试数据界面" },
    ["Safe Step-Teleport Mode (Bypass Distance Flag)"] = { "Mode Teleport Bertahap Aman (Hindari Flag Jarak)", "โหมดเทเลพอร์ตแบบก้าวปลอดภัย (เลี่ยงแฟล็กระยะทาง)", "Chế độ dịch chuyển từng bước an toàn (tránh cờ khoảng cách)", "Безопасный пошаговый телепорт (обход флага дистанции)", "安全分步传送模式（规避距离标记）" },
    ["Anti-AFK (Prevent 20-Min Idle Kick)"] = { "Anti-AFK (Cegah Kick Diam 20 Menit)", "Anti-AFK (ป้องกันถูกเตะเมื่อไม่ขยับ 20 นาที)", "Anti-AFK (chống bị kick khi đứng yên 20 phút)", "Анти-AFK (защита от кика за 20 минут простоя)", "防挂机（防止 20 分钟闲置被踢）" },
    ["Settings"] = { "Pengaturan", "การตั้งค่า", "Cài đặt", "Настройки", "设置" },
    ["Configuration & Persistence"] = { "Konfigurasi & Penyimpanan", "การกำหนดค่าและการบันทึก", "Cấu hình & lưu trữ", "Конфигурация и сохранение", "配置与保存" },
    ["Save Settings"] = { "Simpan Pengaturan", "บันทึกการตั้งค่า", "Lưu cài đặt", "Сохранить настройки", "保存设置" },
    ["Load Settings"] = { "Muat Pengaturan", "โหลดการตั้งค่า", "Tải cài đặt", "Загрузить настройки", "加载设置" },
    ["Control"] = { "Kontrol", "ควบคุม", "Điều khiển", "Управление", "控制" },
    ["Auto Farm Master Control"] = { "Kontrol Utama Auto Farm", "ศูนย์ควบคุม Auto Farm", "Điều khiển chính Auto Farm", "Главное управление автофармом", "自动刷怪总控制" },
    ["Auto Farm Engine (Master Switch)"] = { "Mesin Auto Farm (Saklar Utama)", "ระบบ Auto Farm (สวิตช์หลัก)", "Động cơ Auto Farm (công tắc chính)", "Движок автофарма (главный переключатель)", "自动刷怪引擎（总开关）" },
    ["Target Day & Milestone Condition"] = { "Target Hari & Kondisi Milestone", "วันเป้าหมายและเงื่อนไขเป้าหมาย", "Ngày mục tiêu & điều kiện mốc", "Целевой день и условие этапа", "目标天数与里程碑条件" },
    ["Target Day (Condition: <= Target)"] = { "Hari Target (Kondisi: <= Target)", "วันเป้าหมาย (เงื่อนไข: <= เป้าหมาย)", "Ngày mục tiêu (điều kiện: <= mục tiêu)", "Целевой день (условие: <= цели)", "目标天数（条件：<= 目标）" },
    ["Game Mode & Hardcore Basement Trigger"] = { "Mode Game & Pemicu Basement Hardcore", "โหมดเกมและตัวกระตุ้นห้องใต้ดินฮาร์ดคอร์", "Chế độ game & kích hoạt tầng hầm Hardcore", "Режим игры и запуск подвала Hardcore", "游戏模式与硬核地下室触发" },
    ["Hardcore Mode (Discover Factory & Clear Basement)"] = { "Mode Hardcore (Temukan Pabrik & Bersihkan Basement)", "โหมดฮาร์ดคอร์ (ค้นหาโรงงานและเคลียร์ห้องใต้ดิน)", "Chế độ Hardcore (tìm nhà máy & dọn tầng hầm)", "Режим Hardcore (найти завод и зачистить подвал)", "硬核模式（发现工厂并清理地下室）" },
    ["Auto Vote YES on HardMode Poll"] = { "Vote YA Otomatis di Polling HardMode", "โหวต YES อัตโนมัติในโพล HardMode", "Tự động bình chọn CÓ ở HardMode", "Автоголос «ДА» в опросе HardMode", "在困难模式投票中自动投“是”" },
    ["Raids"] = { "Raid", "เรด", "Raid", "Рейды", "突袭" },
    ["Raid Locations (Uncheck all = Normal Survival)"] = { "Lokasi Raid (Matikan semua = Survival Normal)", "สถานที่เรด (ปิดทั้งหมด = เอาชีวิตรอดปกติ)", "Địa điểm Raid (tắt hết = sinh tồn thường)", "Места рейдов (всё выкл. = обычное выживание)", "突袭地点（全部取消 = 普通生存）" },
    ["Auto Raid Military Base (Weapons & Turrets)"] = { "Auto Raid Markas Militer (Senjata & Turret)", "Auto Raid ฐานทัพ (อาวุธและป้อมปืน)", "Tự động Raid căn cứ quân sự (vũ khí & tháp súng)", "Авторейд военной базы (оружие и турели)", "自动突袭军事基地（武器与炮塔）" },
    ["Auto Raid Nuclear Reactor (Power Plant & Core)"] = { "Auto Raid Reaktor Nuklir (Pembangkit & Inti)", "Auto Raid เตาปฏิกรณ์นิวเคลียร์ (โรงไฟฟ้าและแกนกลาง)", "Tự động Raid lò phản ứng hạt nhân (nhà máy điện & lõi)", "Авторейд ядерного реактора (электростанция и ядро)", "自动突袭核反应堆（发电厂与核心）" },
    ["Auto Raid Haunted Mansion"] = { "Auto Raid Rumah Hantu", "Auto Raid คฤหาสน์ผีสิง", "Tự động Raid biệt thự ma ám", "Авторейд дома с привидениями", "自动突袭鬼屋庄园" },
    ["Base & Clock"] = { "Base & Jam", "ฐานและนาฬิกา", "Căn cứ & đồng hồ", "База и часы", "基地与时钟" },
    ["Base Infrastructure, 5x Farms & Clock Sync"] = { "Infrastruktur Base, 5x Kebun & Sinkron Jam", "โครงสร้างฐาน ฟาร์ม 5 แปลง และซิงก์นาฬิกา", "Hạ tầng căn cứ, 5 ô nông trại & đồng bộ đồng hồ", "Инфраструктура базы, 5 грядок и синхронизация часов", "基地设施、5 块农田与时钟同步" },
    ["Sync with In-Game Clock (Day/Night Protocol)"] = { "Sinkron dengan Jam Game (Protokol Siang/Malam)", "ซิงก์กับนาฬิกาในเกม (โปรโตคอลกลางวัน/กลางคืน)", "Đồng bộ đồng hồ trong game (giao thức ngày/đêm)", "Синхронизация с игровым временем (протокол день/ночь)", "与游戏时钟同步（昼夜协议）" },
    ["Build & Harvest 5x Farm Plots (Auto Eat Carrots)"] = { "Bangun & Panen 5x Petak Kebun (Makan Wortel Otomatis)", "สร้างและเก็บเกี่ยวแปลงฟาร์ม 5 แปลง (กินแครอทอัตโนมัติ)", "Xây & thu hoạch 5 ô nông trại (tự ăn cà rốt)", "Строить и собирать 5 грядок (автоеда моркови)", "建造并收获 5 块农田（自动吃胡萝卜）" },
    ["Auto Eat Hunger Threshold (%)"] = { "Batas Lapar Makan Otomatis (%)", "ระดับความหิวที่กินอัตโนมัติ (%)", "Ngưỡng đói để tự ăn (%)", "Порог голода для автоеды (%)", "自动进食饥饿阈值 (%)" },
    ["Day Multiplier Rush (Auto Craft Beds & Time Machine)"] = { "Percepat Hari (Auto Craft Kasur & Mesin Waktu)", "เร่งตัวคูณวัน (คราฟต์เตียงและไทม์แมชชีนอัตโนมัติ)", "Tăng tốc ngày (tự chế giường & máy thời gian)", "Ускорение дней (автокрафт кроватей и машины времени)", "加速天数（自动制作床与时光机）" },
    ["High-Wave Night Base Defense (Fences, Turrets & Drones)"] = { "Pertahanan Base Malam Gelombang Tinggi (Pagar, Turret & Drone)", "ป้องกันฐานกลางคืนคลื่นสูง (รั้ว ป้อมปืน และโดรน)", "Phòng thủ căn cứ đêm nhiều đợt (hàng rào, tháp súng & drone)", "Защита базы в ночь больших волн (заборы, турели и дроны)", "高波次夜间基地防御（围栏、炮塔与无人机）" },
    ["Emergency Void Fall Recall (< 25% HP)"] = { "Recall Darurat Jatuh ke Void (< 25% HP)", "เรียกกลับฉุกเฉินด้วยการตกโวยด์ (< 25% HP)", "Triệu hồi khẩn cấp bằng rơi Void (< 25% HP)", "Экстренный возврат падением в Void (< 25% HP)", "紧急坠入虚空回城（< 25% 生命）" },
    ["Melee"] = { "Jarak Dekat", "ระยะประชิด", "Cận chiến", "Ближний бой", "近战" },
    ["Melee Kill Aura & Break Aura"] = { "Kill Aura Jarak Dekat & Break Aura", "Kill Aura ระยะประชิดและ Break Aura", "Kill Aura cận chiến & Break Aura", "Kill Aura ближнего боя и Break Aura", "近战 Kill Aura 与 Break Aura" },
    ["Enable Melee Kill Aura (HitTargets)"] = { "Aktifkan Kill Aura Jarak Dekat (HitTargets)", "เปิด Kill Aura ระยะประชิด (HitTargets)", "Bật Kill Aura cận chiến (HitTargets)", "Включить Kill Aura ближнего боя (HitTargets)", "启用近战 Kill Aura (HitTargets)" },
    ["Kill Aura Target Priority"] = { "Prioritas Target Kill Aura", "ลำดับความสำคัญเป้าหมาย Kill Aura", "Ưu tiên mục tiêu Kill Aura", "Приоритет целей Kill Aura", "Kill Aura 目标优先级" },
    ["Ignore Bloaters on Melee (Avoid Explosion Damage)"] = { "Abaikan Bloater saat Jarak Dekat (Hindari Ledakan)", "ข้าม Bloater เมื่อโจมตีระยะประชิด (เลี่ยงความเสียหายจากระเบิด)", "Bỏ qua Bloater khi cận chiến (tránh sát thương nổ)", "Игнорировать Bloater в ближнем бою (избегать урона от взрыва)", "近战时忽略 Bloater（避免爆炸伤害）" },
    ["Auto-Equip Best Melee Weapon"] = { "Pakai Senjata Jarak Dekat Terbaik Otomatis", "สวมอาวุธระยะประชิดที่ดีที่สุดอัตโนมัติ", "Tự trang bị vũ khí cận chiến tốt nhất", "Автоэкипировка лучшего оружия ближнего боя", "自动装备最佳近战武器" },
    ["Auto Special Melee (Power Hammer / Scorchblade / Stalk)"] = { "Skill Khusus Jarak Dekat Otomatis (Power Hammer / Scorchblade / Stalk)", "สกิลพิเศษระยะประชิดอัตโนมัติ (Power Hammer / Scorchblade / Stalk)", "Tự dùng kỹ năng cận chiến đặc biệt (Power Hammer / Scorchblade / Stalk)", "Авто-спецприём ближнего боя (Power Hammer / Scorchblade / Stalk)", "自动近战特殊技能（Power Hammer / Scorchblade / Stalk）" },
    ["Show Kill Aura Target Highlight"] = { "Tampilkan Highlight Target Kill Aura", "แสดงไฮไลต์เป้าหมาย Kill Aura", "Hiện highlight mục tiêu Kill Aura", "Показывать подсветку цели Kill Aura", "显示 Kill Aura 目标高亮" },
    ["Kill Aura Base Range (Studs)"] = { "Jangkauan Dasar Kill Aura (Studs)", "ระยะพื้นฐาน Kill Aura (Studs)", "Tầm cơ bản Kill Aura (Studs)", "Базовая дальность Kill Aura (Studs)", "Kill Aura 基础范围（Studs）" },
    ["Kill Aura Swing Delay (Seconds)"] = { "Jeda Ayunan Kill Aura (Detik)", "ระยะหน่วงการฟัน Kill Aura (วินาที)", "Độ trễ vung Kill Aura (giây)", "Задержка удара Kill Aura (сек.)", "Kill Aura 挥击延迟（秒）" },
    ["Enable Break Aura (Auto Farm Barrels, Scrap Piles, Cars)"] = { "Aktifkan Break Aura (Farm Tong, Tumpukan Scrap, Mobil)", "เปิด Break Aura (ฟาร์มถัง กองเศษเหล็ก และรถ)", "Bật Break Aura (tự phá thùng, đống phế liệu, xe)", "Включить Break Aura (автофарм бочек, куч лома, машин)", "启用 Break Aura（自动破坏木桶、废料堆、汽车）" },
    ["Break Aura Range (Studs)"] = { "Jangkauan Break Aura (Studs)", "ระยะ Break Aura (Studs)", "Tầm Break Aura (Studs)", "Дальность Break Aura (Studs)", "Break Aura 范围（Studs）" },
    ["Aim & Shoot"] = { "Bidik & Tembak", "เล็งและยิง", "Ngắm & bắn", "Прицел и стрельба", "瞄准与射击" },
    ["Silent Aim (360 Omni-Lock PvE), Auto Shoot & Aimbot"] = { "Silent Aim (Kunci 360° PvE), Auto Shoot & Aimbot", "Silent Aim (ล็อก 360° PvE), Auto Shoot และ Aimbot", "Silent Aim (khóa 360° PvE), Auto Shoot & Aimbot", "Silent Aim (круговой захват PvE), Auto Shoot и Aimbot", "静默瞄准（360° 全向锁定 PvE）、自动射击与自瞄" },
    ["Enable Silent Aim (Manual Click -> Bends Bullets to Nearest Mob)"] = { "Aktifkan Silent Aim (Klik Manual -> Peluru Membelok ke Mob Terdekat)", "เปิด Silent Aim (คลิกเอง -> กระสุนเบนไปหามอนสเตอร์ใกล้สุด)", "Bật Silent Aim (bắn tay -> đạn tự bẻ cong tới quái gần nhất)", "Включить Silent Aim (ручной выстрел -> пули летят в ближайшего моба)", "启用静默瞄准（手动点击 -> 子弹自动转向最近怪物）" },
    ["Enable Smart Auto Shoot (Fully Automatic Firing at Clear Targets)"] = { "Aktifkan Smart Auto Shoot (Tembak Otomatis Penuh ke Target Terlihat)", "เปิด Smart Auto Shoot (ยิงอัตโนมัติเต็มรูปแบบใส่เป้าหมายที่มองเห็น)", "Bật Smart Auto Shoot (tự động bắn liên tục vào mục tiêu rõ ràng)", "Включить Smart Auto Shoot (полностью автоматическая стрельба по видимым целям)", "启用智能自动射击（对可见目标全自动开火）" },
    ["Draw Virtual Bullet Line to Target Before Shooting"] = { "Gambar Garis Peluru Virtual ke Target Sebelum Menembak", "วาดเส้นกระสุนเสมือนไปยังเป้าหมายก่อนยิง", "Vẽ đường đạn ảo tới mục tiêu trước khi bắn", "Рисовать линию виртуальной пули до цели перед выстрелом", "开火前绘制到目标的虚拟弹道线" },
    ["Target Priority (PvE Mobs)"] = { "Prioritas Target (Mob PvE)", "ลำดับเป้าหมาย (มอนสเตอร์ PvE)", "Ưu tiên mục tiêu (quái PvE)", "Приоритет целей (мобы PvE)", "目标优先级（PvE 怪物）" },
    ["Max Target Range (Studs)"] = { "Jangkauan Target Maksimum (Studs)", "ระยะเป้าหมายสูงสุด (Studs)", "Tầm mục tiêu tối đa (Studs)", "Макс. дальность цели (Studs)", "最大目标范围（Studs）" },
    ["Also Target Military Turrets"] = { "Bidik Juga Turret Militer", "เล็งป้อมปืนทหารด้วย", "Nhắm cả tháp súng quân sự", "Также целиться в военные турели", "同时瞄准军事炮塔" },
    ["Gun Mods"] = { "Mod Senjata", "ม็อดปืน", "Mod súng", "Моды оружия", "枪械修改" },
    ["Gun Modifications & Auto Upgrades"] = { "Modifikasi Senjata & Upgrade Otomatis", "การดัดแปลงปืนและอัปเกรดอัตโนมัติ", "Chỉnh sửa súng & tự nâng cấp", "Модификации оружия и автоулучшения", "枪械修改与自动升级" },
    ["Fast Fire Rate (Stable High DPS - Up to 20 rps)"] = { "Kecepatan Tembak Tinggi (DPS Tinggi Stabil - Hingga 20 rps)", "ยิงเร็ว (DPS สูงคงที่ - สูงสุด 20 นัด/วินาที)", "Tốc độ bắn nhanh (DPS cao ổn định - tối đa 20 rps)", "Высокая скорострельность (стабильный DPS - до 20 в/с)", "高射速（稳定高 DPS - 最高 20 发/秒）" },
    ["Fire Rate Multiplier"] = { "Pengali Kecepatan Tembak", "ตัวคูณอัตราการยิง", "Hệ số tốc độ bắn", "Множитель скорострельности", "射速倍率" },
    ["No Recoil"] = { "Tanpa Recoil", "ไม่มีแรงสะท้อน", "Không giật", "Без отдачи", "无后坐力" },
    ["No Camera Shake"] = { "Tanpa Getaran Kamera", "ไม่มีกล้องสั่น", "Không rung camera", "Без тряски камеры", "无镜头抖动" },
    ["No Bullet Spread (100% Accuracy)"] = { "Tanpa Sebaran Peluru (Akurasi 100%)", "ไม่มีกระสุนกระจาย (แม่นยำ 100%)", "Không tản đạn (chính xác 100%)", "Без разброса пуль (100% точность)", "无子弹散布（100% 精准）" },
    ["Auto Reload & Auto Fuel Weapons"] = { "Reload Otomatis & Isi Bahan Bakar Senjata", "รีโหลดและเติมเชื้อเพลิงอาวุธอัตโนมัติ", "Tự nạp đạn & tiếp nhiên liệu cho vũ khí", "Автоперезарядка и автозаправка оружия", "自动换弹与自动加燃料" },
    ["Force Automatic Fire on All Guns"] = { "Paksa Tembak Otomatis di Semua Senjata", "บังคับยิงอัตโนมัติกับปืนทุกกระบอก", "Ép bắn tự động cho mọi súng", "Принудительная автоматическая стрельба для всех стволов", "强制所有枪械全自动射击" },
    ["Instant Charge & No Minigun WarmUp"] = { "Charge Instan & Tanpa Pemanasan Minigun", "ชาร์จทันทีและไม่ต้องวอร์มมินิกัน", "Nạp lực tức thì & không khởi động Minigun", "Мгновенный заряд и без раскрутки минигана", "瞬间蓄力且无需加特林预热" },
    ["Max Penetration & Ricochet Bounce"] = { "Penetrasi Maksimal & Pantulan Ricochet", "การเจาะทะลุสูงสุดและกระสุนสะท้อน", "Xuyên thấu tối đa & đạn nảy", "Макс. пробитие и рикошет", "最大穿透与跳弹" },
    ["Bullet Preserve (Client-Only - May Cause Ghost Bullets When Server Mag Is Empty)"] = { "Bullet Preserve (Client-Only - Bisa Menyebabkan Peluru Hantu Saat Magasin Server Kosong)", "Bullet Preserve (เฉพาะฝั่งไคลเอนต์ - อาจทำให้เกิดกระสุนผีเมื่อแม็กกาซีนฝั่งเซิร์ฟเวอร์หมด)", "Bullet Preserve (chỉ phía client - có thể gây đạn ảo khi hết băng ở server)", "Bullet Preserve (только клиент - возможны «призрачные» пули, когда магазин на сервере пуст)", "保留子弹（仅客户端 - 服务器弹匣为空时可能出现幽灵子弹）" },
    ["Auto Attach Suppressors to Guns"] = { "Pasang Peredam Otomatis ke Senjata", "ติดตั้งท่อเก็บเสียงกับปืนอัตโนมัติ", "Tự gắn giảm thanh cho súng", "Автоустановка глушителей на оружие", "自动为枪械安装消音器" },
    ["Keybinds"] = { "Tombol Pintas", "คีย์ลัด", "Phím tắt", "Горячие клавиши", "快捷键" },
    ["Universal Class Ability Keybinds (X & C)"] = { "Tombol Kemampuan Kelas Universal (X & C)", "คีย์สกิลคลาสทั่วไป (X และ C)", "Phím kỹ năng lớp chung (X & C)", "Универсальные клавиши способностей класса (X и C)", "通用职业技能按键（X 与 C）" },
    ["Auto Activate Ability 1 (X) Off Cooldown"] = { "Aktifkan Kemampuan 1 (X) Otomatis Saat Cooldown Selesai", "ใช้สกิล 1 (X) อัตโนมัติเมื่อคูลดาวน์เสร็จ", "Tự dùng kỹ năng 1 (X) khi hết hồi chiêu", "Автоактивация способности 1 (X) после перезарядки", "技能 1 (X) 冷却完毕后自动释放" },
    ["Auto Activate Ability 2 (C) Off Cooldown"] = { "Aktifkan Kemampuan 2 (C) Otomatis Saat Cooldown Selesai", "ใช้สกิล 2 (C) อัตโนมัติเมื่อคูลดาวน์เสร็จ", "Tự dùng kỹ năng 2 (C) khi hết hồi chiêu", "Автоактивация способности 2 (C) после перезарядки", "技能 2 (C) 冷却完毕后自动释放" },
    ["Psychic / Outlaw / Hacker"] = { "Psychic / Outlaw / Hacker", "Psychic / Outlaw / Hacker", "Psychic / Outlaw / Hacker", "Psychic / Outlaw / Hacker", "Psychic / Outlaw / Hacker" },
    ["Psychic, Outlaw & Hacker Class Automation"] = { "Otomatisasi Kelas Psychic, Outlaw & Hacker", "ระบบอัตโนมัติคลาส Psychic, Outlaw และ Hacker", "Tự động hóa lớp Psychic, Outlaw & Hacker", "Автоматизация классов Psychic, Outlaw и Hacker", "Psychic、Outlaw 与 Hacker 职业自动化" },
    ["Free Psychic: Auto Bind All Backpack Guns to Remote Arsenal"] = { "Free Psychic: Ikat Semua Senjata Tas ke Remote Arsenal Otomatis", "Free Psychic: ผูกปืนทั้งหมดในกระเป๋ากับ Remote Arsenal อัตโนมัติ", "Free Psychic: tự gán mọi súng trong balo vào Remote Arsenal", "Free Psychic: автопривязка всех стволов из рюкзака к Remote Arsenal", "免费 Psychic：自动将背包内所有枪绑定到 Remote Arsenal" },
    ["Psychic: Auto Shoot & Reload Remote Arsenal"] = { "Psychic: Tembak & Reload Remote Arsenal Otomatis", "Psychic: ยิงและรีโหลด Remote Arsenal อัตโนมัติ", "Psychic: tự bắn & nạp đạn Remote Arsenal", "Psychic: автострельба и перезарядка Remote Arsenal", "Psychic：自动射击并装填 Remote Arsenal" },
    ["Outlaw: Auto Quickdraw (6x Instant Headshot Burst)"] = { "Outlaw: Quickdraw Otomatis (Rentetan 6x Headshot Instan)", "Outlaw: Quickdraw อัตโนมัติ (ยิงหัวทันที 6 นัดรัว)", "Outlaw: tự Quickdraw (6 phát headshot tức thì)", "Outlaw: авто-Quickdraw (6 мгновенных выстрелов в голову)", "Outlaw：自动 Quickdraw（瞬间 6 连爆头）" },
    ["Outlaw: Auto Unstuck Quickdraw (Fix Freeze & Control Lock)"] = { "Outlaw: Lepas Macet Quickdraw Otomatis (Atasi Beku & Kontrol Terkunci)", "Outlaw: แก้ Quickdraw ค้างอัตโนมัติ (แก้ตัวละครค้างและควบคุมไม่ได้)", "Outlaw: tự gỡ kẹt Quickdraw (sửa đơ & khóa điều khiển)", "Outlaw: автоисправление зависания Quickdraw (фикс заморозки и блокировки управления)", "Outlaw：自动解除 Quickdraw 卡死（修复冻结与操作锁定）" },
    ["Hacker: Smart Infiltrate (Target Cluster Center)"] = { "Hacker: Infiltrate Cerdas (Targetkan Pusat Kerumunan)", "Hacker: Infiltrate อัจฉริยะ (เล็งกลางกลุ่มเป้าหมาย)", "Hacker: Infiltrate thông minh (nhắm tâm cụm mục tiêu)", "Hacker: умный Infiltrate (центр скопления целей)", "Hacker：智能渗透（瞄准目标群中心）" },
    ["Hacker: Smart System Override (AoE Detonation)"] = { "Hacker: System Override Cerdas (Ledakan Area)", "Hacker: System Override อัจฉริยะ (ระเบิดวงกว้าง)", "Hacker: System Override thông minh (nổ diện rộng)", "Hacker: умный System Override (взрыв по площади)", "Hacker：智能系统覆写（范围引爆）" },
    ["Min Infected Zombies for System Override"] = { "Zombie Terinfeksi Minimum untuk System Override", "จำนวนซอมบี้ติดไวรัสขั้นต่ำสำหรับ System Override", "Số zombie nhiễm tối thiểu để System Override", "Мин. число зараженных зомби для System Override", "触发系统覆写所需的最少感染僵尸数" },
    ["Hacker: Auto Shoot Prioritizes Virus Targets (5x Buff)"] = { "Hacker: Auto Shoot Prioritaskan Target Virus (Buff 5x)", "Hacker: Auto Shoot ให้ความสำคัญเป้าหมายติดไวรัส (บัฟ 5 เท่า)", "Hacker: Auto Shoot ưu tiên mục tiêu nhiễm virus (buff 5x)", "Hacker: Auto Shoot в приоритете цели с вирусом (бафф 5x)", "Hacker：自动射击优先攻击带病毒目标（5 倍增益）" },
    ["Hacker: Panic Override Trigger HP (%)"] = { "Hacker: HP Pemicu Panic Override (%)", "Hacker: HP ที่เริ่ม Panic Override (%)", "Hacker: HP kích hoạt Panic Override (%)", "Hacker: HP для запуска Panic Override (%)", "Hacker：恐慌覆写触发生命值 (%)" },
    ["Other Classes"] = { "Kelas Lain", "คลาสอื่น ๆ", "Các lớp khác", "Другие классы", "其他职业" },
    ["Necromancer, Alchemist, Operator, Commander & Vanguard"] = { "Necromancer, Alchemist, Operator, Commander & Vanguard", "Necromancer, Alchemist, Operator, Commander และ Vanguard", "Necromancer, Alchemist, Operator, Commander & Vanguard", "Necromancer, Alchemist, Operator, Commander и Vanguard", "Necromancer、Alchemist、Operator、Commander 与 Vanguard" },
    ["Necromancer: Auto Summon Undead Allies"] = { "Necromancer: Panggil Sekutu Undead Otomatis", "Necromancer: เรียกพันธมิตรอันเดดอัตโนมัติ", "Necromancer: tự triệu hồi đồng minh undead", "Necromancer: автопризыв союзников-нежити", "Necromancer：自动召唤亡灵盟友" },
    ["Necromancer Summon Type"] = { "Jenis Panggilan Necromancer", "ชนิดการเรียกของ Necromancer", "Loại triệu hồi Necromancer", "Тип призыва Necromancer", "Necromancer 召唤类型" },
    ["Necromancer: Recall All Summons Now"] = { "Necromancer: Tarik Semua Panggilan Sekarang", "Necromancer: เรียกสัตว์อัญเชิญทั้งหมดกลับทันที", "Necromancer: thu hồi mọi vật triệu hồi ngay", "Necromancer: немедленно отозвать всех призванных", "Necromancer：立即召回所有召唤物" },
    ["Alchemist: Auto Brew Potions & Compounds"] = { "Alchemist: Racik Ramuan & Senyawa Otomatis", "Alchemist: ปรุงยาและสารประกอบอัตโนมัติ", "Alchemist: tự pha thuốc & hợp chất", "Alchemist: автоварка зелий и составов", "Alchemist：自动酿造药水与化合物" },
    ["Alchemist Potion Selection"] = { "Pilihan Ramuan Alchemist", "เลือกยา Alchemist", "Chọn thuốc của Alchemist", "Выбор зелья Alchemist", "Alchemist 药水选择" },
    ["Alchemist: Instant Detonate Thrown Potions/Molotovs"] = { "Alchemist: Ledakkan Instan Ramuan/Molotov yang Dilempar", "Alchemist: จุดระเบิดยา/โมโลตอฟที่ขว้างทันที", "Alchemist: kích nổ ngay thuốc/Molotov đã ném", "Alchemist: мгновенный подрыв брошенных зелий/молотовых", "Alchemist：立即引爆投掷的药水/燃烧瓶" },
    ["Operator: Auto Manage Combat Drone Targeting"] = { "Operator: Atur Target Combat Drone Otomatis", "Operator: จัดการเป้าหมายของ Combat Drone อัตโนมัติ", "Operator: tự quản lý mục tiêu Combat Drone", "Operator: автоуправление целями Combat Drone", "Operator：自动管理战斗无人机目标" },
    ["Combat Drone Targeting Mode"] = { "Mode Target Combat Drone", "โหมดเป้าหมาย Combat Drone", "Chế độ nhắm mục tiêu Combat Drone", "Режим выбора целей Combat Drone", "战斗无人机目标模式" },
    ["Operator: Auto Dance Combat Drone (Hunts Zombies One by One <= 200 studs)"] = { "Operator: Combat Drone Menari Otomatis (Buru Zombie Satu per Satu <= 200 studs)", "Operator: Combat Drone เต้นอัตโนมัติ (ไล่ล่าซอมบี้ทีละตัว <= 200 studs)", "Operator: Combat Drone tự múa (săn từng zombie <= 200 studs)", "Operator: авто-танец Combat Drone (охота на зомби по одному <= 200 studs)", "Operator：战斗无人机自动追击（逐个猎杀僵尸 <= 200 studs）" },
    ["Commander: Auto Call Airstrike on Zombie Clusters"] = { "Commander: Panggil Serangan Udara Otomatis ke Kerumunan Zombie", "Commander: เรียกโจมตีทางอากาศใส่กลุ่มซอมบี้อัตโนมัติ", "Commander: tự gọi không kích vào cụm zombie", "Commander: автовызов авиаудара по скоплениям зомби", "Commander：自动对僵尸群呼叫空袭" },
    ["Vanguard: Auto Charge & Stun Enemies"] = { "Vanguard: Charge & Stun Musuh Otomatis", "Vanguard: พุ่งชนและทำให้ศัตรูมึนงงอัตโนมัติ", "Vanguard: tự lao tới & choáng kẻ địch", "Vanguard: авто-рывок и оглушение врагов", "Vanguard：自动冲锋并眩晕敌人" },
    ["Vanguard: Auto Counter Shield Shockwave"] = { "Vanguard: Gelombang Kejut Perisai Counter Otomatis", "Vanguard: คลื่นกระแทกโล่ตอบโต้อัตโนมัติ", "Vanguard: tự phản đòn sóng xung kích khiên", "Vanguard: автоконтрудар ударной волной щита", "Vanguard：自动盾牌反击冲击波" },
    ["Dullahan: Auto Toss (Throws Head at Nearest Target in Range)"] = { "Dullahan: Lempar Otomatis (Lempar Kepala ke Target Terdekat dalam Jangkauan)", "Dullahan: ขว้างอัตโนมัติ (ขว้างหัวใส่เป้าหมายใกล้สุดในระยะ)", "Dullahan: tự ném (ném đầu vào mục tiêu gần nhất trong tầm)", "Dullahan: автобросок (бросает голову в ближайшую цель в радиусе)", "Dullahan：自动投掷（向范围内最近目标投掷头颅）" },
    ["Scavenger Lv3: Unlock Native Wall Highlight on Nearby Items"] = { "Scavenger Lv3: Buka Highlight Tembus Dinding Bawaan pada Item Terdekat", "Scavenger Lv3: ปลดล็อกไฮไลต์ทะลุกำแพงดั้งเดิมบนไอเทมใกล้ตัว", "Scavenger Lv3: mở highlight xuyên tường gốc cho vật phẩm gần", "Scavenger Lv3: разблокировать встроенную подсветку предметов сквозь стены", "Scavenger Lv3：解锁附近物品的原生透墙高亮" },
    ["Event Mode"] = { "Mode Event", "โหมดอีเวนต์", "Chế độ sự kiện", "Режим события", "活动模式" },
    ["Endless Night Loot (Backpack Holds Food Only, Auto Loots Crates/Scrap, Skips Gas)"] = { "Loot Endless Night (Tas Hanya Berisi Makanan, Auto Loot Peti/Scrap, Lewati Gas)", "Loot Endless Night (กระเป๋าเก็บแค่อาหาร เก็บกล่อง/เศษเหล็กอัตโนมัติ ข้ามแก๊ส)", "Loot Endless Night (balo chỉ chứa đồ ăn, tự nhặt rương/phế liệu, bỏ qua Gas)", "Лут Endless Night (рюкзак только для еды, автосбор ящиков/лома, пропуск Gas)", "无尽之夜拾取（背包仅存食物，自动拾取箱子/废料，跳过汽油）" },
    ["Auto Detect Endless Night (Eternal Night Event)"] = { "Deteksi Endless Night Otomatis (Event Eternal Night)", "ตรวจจับ Endless Night อัตโนมัติ (อีเวนต์ Eternal Night)", "Tự nhận diện Endless Night (sự kiện Eternal Night)", "Автоопределение Endless Night (событие Eternal Night)", "自动检测无尽之夜（Eternal Night 活动）" },
    ["Auto Craft Ammo via Remote"] = { "Craft Amunisi Otomatis via Remote", "คราฟต์กระสุนอัตโนมัติผ่าน Remote", "Tự chế đạn qua Remote", "Автокрафт патронов через Remote", "通过 Remote 自动制作弹药" },
    ["Ammo Craft Type"] = { "Jenis Amunisi yang Dibuat", "ชนิดกระสุนที่คราฟต์", "Loại đạn chế tạo", "Тип создаваемых патронов", "制作弹药类型" },
    ["Max Ammo Reserve Cap in Inventory"] = { "Batas Cadangan Amunisi Maksimum di Inventaris", "เพดานกระสุนสำรองสูงสุดในคลัง", "Giới hạn đạn dự trữ tối đa trong kho", "Макс. запас патронов в инвентаре", "背包弹药储备上限" },
    ["Craft Ammo Now via Remote"] = { "Craft Amunisi Sekarang via Remote", "คราฟต์กระสุนทันทีผ่าน Remote", "Chế đạn ngay qua Remote", "Создать патроны сейчас через Remote", "立即通过 Remote 制作弹药" },
    ["Backpack"] = { "Tas", "กระเป๋า", "Balo", "Рюкзак", "背包" },
    ["Backpack Sack Auto-Loot & Instant Weapon Restore"] = { "Auto-Loot Karung Tas & Pemulihan Senjata Instan", "เก็บของลงถุงกระเป๋าอัตโนมัติและคืนอาวุธทันที", "Tự nhặt vào túi balo & khôi phục vũ khí tức thì", "Автосбор в мешок рюкзака и мгновенное восстановление оружия", "背包自动拾取与武器即时恢复" },
    ["Auto Loot Gas, Scrap, Battery, Hearts into Backpack Sack"] = { "Auto Loot Gas, Scrap, Baterai, Hati ke Karung Tas", "เก็บ Gas เศษเหล็ก แบตเตอรี่ และหัวใจลงถุงกระเป๋าอัตโนมัติ", "Tự nhặt Gas, phế liệu, pin, tim vào túi balo", "Автосбор Gas, лома, батарей и сердец в мешок рюкзака", "自动将汽油、废料、电池、心脏拾入背包袋" },
    ["Backpack Tier & Slot Capacity"] = { "Tier Tas & Kapasitas Slot", "ระดับกระเป๋าและความจุช่อง", "Cấp balo & sức chứa ô", "Уровень рюкзака и число слотов", "背包等级与格子容量" },
    ["Never Equip Looted Weapons/Items to Hand (Roblox Bag)"] = { "Jangan Pernah Pegang Senjata/Item Hasil Loot (Tas Roblox)", "ไม่ถือของ/อาวุธที่เก็บมาไว้ในมือ (กระเป๋า Roblox)", "Không bao giờ cầm vũ khí/vật phẩm đã nhặt lên tay (túi Roblox)", "Не брать в руки добытое оружие/предметы (сумка Roblox)", "不将拾取的武器/物品装备到手上（Roblox 背包）" },
    ["Auto Loot All Other Items (Blueprints, Guns, Ammo, Meds, Throwables)"] = { "Auto Loot Semua Item Lain (Blueprint, Senjata, Amunisi, Obat, Lemparan)", "เก็บไอเทมอื่นทั้งหมดอัตโนมัติ (แบบพิมพ์เขียว ปืน กระสุน ยา ของขว้าง)", "Tự nhặt mọi vật phẩm khác (bản vẽ, súng, đạn, thuốc, vật ném)", "Автосбор всех остальных предметов (чертежи, оружие, патроны, медикаменты, метательное)", "自动拾取其他所有物品（蓝图、枪、弹药、药品、投掷物）" },
    ["Auto Loot Radius (Max 15 Studs Safe)"] = { "Radius Auto Loot (Aman Maks 15 Studs)", "รัศมีเก็บของอัตโนมัติ (ปลอดภัยสูงสุด 15 Studs)", "Bán kính tự nhặt (an toàn tối đa 15 Studs)", "Радиус автосбора (безопасно до 15 Studs)", "自动拾取半径（安全上限 15 Studs）" },
    ["Ignore Items Stored on Base Shelves (OnShelf)"] = { "Abaikan Item di Rak Base (OnShelf)", "ข้ามไอเทมที่เก็บบนชั้นวางในฐาน (OnShelf)", "Bỏ qua vật phẩm trên kệ căn cứ (OnShelf)", "Игнорировать предметы на полках базы (OnShelf)", "忽略基地货架上的物品 (OnShelf)" },
    ["Generator"] = { "Generator", "เครื่องปั่นไฟ", "Máy phát điện", "Генератор", "发电机" },
    ["Generator Auto-Empty & Drop Setting"] = { "Pengaturan Kosongkan & Jatuhkan Otomatis di Generator", "การตั้งค่าเทของอัตโนมัติที่เครื่องปั่นไฟ", "Cài đặt tự dỡ đồ & thả ở máy phát điện", "Настройки автовыгрузки у генератора", "发电机自动清空与丢弃设置" },
    ["Auto Empty & Sort Backpack near Generator (Gas->Gen, Scrap->Shredder)"] = { "Kosongkan & Urutkan Tas Otomatis dekat Generator (Gas->Gen, Scrap->Shredder)", "เทและจัดเรียงกระเป๋าอัตโนมัติใกล้เครื่องปั่นไฟ (Gas->Gen, Scrap->Shredder)", "Tự dỡ & sắp xếp balo gần máy phát (Gas->Gen, Scrap->Shredder)", "Автовыгрузка и сортировка рюкзака у генератора (Gas->Gen, Scrap->Shredder)", "在发电机附近自动清空并分类背包（汽油->发电机，废料->粉碎机）" },
    ["Drop Items Distance around Generator (Studs, Max 10000)"] = { "Jarak Jatuhkan Item di Sekitar Generator (Studs, Maks 10000)", "ระยะวางไอเทมรอบเครื่องปั่นไฟ (Studs สูงสุด 10000)", "Khoảng cách thả đồ quanh máy phát (Studs, tối đa 10000)", "Дистанция выгрузки вокруг генератора (Studs, макс. 10000)", "发电机周围丢弃物品距离（Studs，最大 10000）" },
    ["Auto Fuel Generator at Base (Gas Cans)"] = { "Isi Bahan Bakar Generator Otomatis di Base (Jeriken Gas)", "เติมเชื้อเพลิงเครื่องปั่นไฟที่ฐานอัตโนมัติ (ถังแก๊ส)", "Tự đổ nhiên liệu máy phát ở căn cứ (can Gas)", "Автозаправка генератора на базе (канистры Gas)", "在基地自动给发电机加油（汽油桶）" },
    ["Fuel Generator When Below (%)"] = { "Isi Generator Saat Di Bawah (%)", "เติมเครื่องปั่นไฟเมื่อต่ำกว่า (%)", "Đổ nhiên liệu khi dưới (%)", "Заправлять генератор при уровне ниже (%)", "低于以下比例时给发电机加油 (%)" },
    ["Auto Feed Shredder/Scraper at Base (Scrap/Battery/Hearts)"] = { "Beri Makan Shredder/Scraper Otomatis di Base (Scrap/Baterai/Hati)", "ป้อน Shredder/Scraper ที่ฐานอัตโนมัติ (เศษเหล็ก/แบตเตอรี่/หัวใจ)", "Tự nạp Shredder/Scraper ở căn cứ (phế liệu/pin/tim)", "Автоподача в Shredder/Scraper на базе (лом/батареи/сердца)", "在基地自动投喂粉碎机（废料/电池/心脏）" },
    ["Survival"] = { "Bertahan Hidup", "เอาชีวิตรอด", "Sinh tồn", "Выживание", "生存" },
    ["Smart Food, Auto Heal, Revive, Crates & Safe Interacting"] = { "Makanan Cerdas, Heal Otomatis, Revive, Peti & Interaksi Aman", "อาหารอัจฉริยะ รักษาอัตโนมัติ ชุบชีวิต กล่อง และการโต้ตอบที่ปลอดภัย", "Ăn thông minh, tự hồi máu, cứu đồng đội, rương & tương tác an toàn", "Умная еда, автолечение, воскрешение, ящики и безопасное взаимодействие", "智能进食、自动治疗、复活、箱子与安全交互" },
    ["Auto Eat (Endless Night: Drops Food From Backpack and Eats It)"] = { "Makan Otomatis (Endless Night: Keluarkan Makanan dari Tas lalu Makan)", "กินอัตโนมัติ (Endless Night: ดึงอาหารจากกระเป๋ามากิน)", "Tự ăn (Endless Night: lấy đồ ăn từ balo ra ăn)", "Автоеда (Endless Night: достаёт еду из рюкзака и ест)", "自动进食（无尽之夜：从背包取出食物食用）" },
    ["Smart Food Eat Threshold (%)"] = { "Batas Makan Cerdas (%)", "ระดับกินอาหารอัจฉริยะ (%)", "Ngưỡng ăn thông minh (%)", "Порог умной еды (%)", "智能进食阈值 (%)" },
    ["Auto Heal (Bandage / Medkit / Compound R)"] = { "Heal Otomatis (Perban / Medkit / Compound R)", "รักษาอัตโนมัติ (ผ้าพันแผล / ชุดปฐมพยาบาล / Compound R)", "Tự hồi máu (băng gạc / Medkit / Compound R)", "Автолечение (бинт / аптечка / Compound R)", "自动治疗（绷带 / 医疗包 / Compound R）" },
    ["Auto Heal Health Threshold (% HP)"] = { "Batas HP Heal Otomatis (% HP)", "ระดับเลือดที่รักษาอัตโนมัติ (% HP)", "Ngưỡng máu tự hồi (% HP)", "Порог HP для автолечения (% HP)", "自动治疗生命阈值（% HP）" },
    ["Auto Revive Nearby Downed Teammates (Bandage/Medkit)"] = { "Revive Otomatis Rekan Tumbang di Dekat (Perban/Medkit)", "ชุบชีวิตเพื่อนร่วมทีมที่ล้มอยู่ใกล้ ๆ อัตโนมัติ (ผ้าพันแผล/ชุดปฐมพยาบาล)", "Tự cứu đồng đội gục gần đó (băng gạc/Medkit)", "Автовоскрешение павших союзников рядом (бинт/аптечка)", "自动救援附近倒地队友（绷带/医疗包）" },
    ["Auto Revive Range (Studs)"] = { "Jangkauan Revive Otomatis (Studs)", "ระยะชุบชีวิตอัตโนมัติ (Studs)", "Tầm tự cứu (Studs)", "Дальность автовоскрешения (Studs)", "自动救援范围（Studs）" },
    ["No Slowdown While Using Bandage / Medical"] = { "Tanpa Perlambatan Saat Memakai Perban / Medis", "ไม่ช้าลงขณะใช้ผ้าพันแผล / ของแพทย์", "Không bị chậm khi dùng băng gạc / y tế", "Без замедления при использовании бинтов / медикаментов", "使用绷带/医疗物品时不减速" },
    ["Suppress Routine Popups (Mute Crate/Generator Popup Spam)"] = { "Sembunyikan Popup Rutin (Bungkam Spam Popup Peti/Generator)", "ซ่อนป๊อปอัปทั่วไป (ปิดป๊อปอัปกล่อง/เครื่องปั่นไฟที่เด้งรัว)", "Ẩn popup thường lệ (tắt spam popup rương/máy phát)", "Скрывать рутинные уведомления (без спама о ящиках/генераторе)", "屏蔽常规弹窗（静音箱子/发电机弹窗刷屏）" },
    ["Auto Open Supply Crates"] = { "Buka Peti Suplai Otomatis", "เปิดกล่องเสบียงอัตโนมัติ", "Tự mở rương tiếp tế", "Автооткрытие ящиков с припасами", "自动开启补给箱" },
    ["Auto Open Crates Range (Studs)"] = { "Jangkauan Buka Peti Otomatis (Studs)", "ระยะเปิดกล่องอัตโนมัติ (Studs)", "Tầm tự mở rương (Studs)", "Дальность автооткрытия ящиков (Studs)", "自动开箱范围（Studs）" },
    ["Instant ProximityPrompt Completion (0s Hold Time)"] = { "Selesaikan ProximityPrompt Instan (Tahan 0 Detik)", "ทำ ProximityPrompt สำเร็จทันที (ค้าง 0 วินาที)", "Hoàn tất ProximityPrompt tức thì (giữ 0 giây)", "Мгновенное выполнение ProximityPrompt (удержание 0 с)", "瞬间完成 ProximityPrompt（按住 0 秒）" },
    ["Auto Complete / Fix Power Plants & Objectives"] = { "Selesaikan / Perbaiki Pembangkit & Objektif Otomatis", "ทำ/ซ่อมโรงไฟฟ้าและเป้าหมายภารกิจอัตโนมัติ", "Tự hoàn thành / sửa nhà máy điện & mục tiêu", "Автозавершение / ремонт электростанций и целей", "自动完成/修复发电厂与任务目标" },
    ["Auto Electric Repair Remote on Proximity"] = { "Perbaikan Listrik Remote Otomatis saat Dekat", "ซ่อมระบบไฟฟ้าผ่าน Remote อัตโนมัติเมื่ออยู่ใกล้", "Tự sửa điện qua Remote khi lại gần", "Авторемонт электрики через Remote вблизи", "靠近时自动通过 Remote 修复电力" },
    ["Structures"] = { "Bangunan", "สิ่งก่อสร้าง", "Công trình", "Постройки", "建筑" },
    ["Structure Repair Aura & Base Defense"] = { "Aura Perbaikan Bangunan & Pertahanan Base", "ออร่าซ่อมสิ่งก่อสร้างและป้องกันฐาน", "Aura sửa công trình & phòng thủ căn cứ", "Аура ремонта построек и защита базы", "建筑修复光环与基地防御" },
    ["Enable Structure Repair Aura (Generator, Walls, Turrets)"] = { "Aktifkan Aura Perbaikan Bangunan (Generator, Dinding, Turret)", "เปิดออร่าซ่อมสิ่งก่อสร้าง (เครื่องปั่นไฟ กำแพง ป้อมปืน)", "Bật Aura sửa công trình (máy phát, tường, tháp súng)", "Включить ауру ремонта построек (генератор, стены, турели)", "启用建筑修复光环（发电机、墙壁、炮塔）" },
    ["Repair Aura Range (Studs)"] = { "Jangkauan Aura Perbaikan (Studs)", "ระยะออร่าซ่อม (Studs)", "Tầm Aura sửa (Studs)", "Дальность ауры ремонта (Studs)", "修复光环范围（Studs）" },
    ["Repair Aura Cooldown (s)"] = { "Cooldown Aura Perbaikan (d)", "คูลดาวน์ออร่าซ่อม (วิ)", "Hồi Aura sửa (giây)", "Перезарядка ауры ремонта (с)", "修复光环冷却（秒）" },
    ["Auto Upgrade Structures (Fence, Gate, Electric Fence, Watchtower)"] = { "Upgrade Bangunan Otomatis (Pagar, Gerbang, Pagar Listrik, Menara Pengawas)", "อัปเกรดสิ่งก่อสร้างอัตโนมัติ (รั้ว ประตู รั้วไฟฟ้า หอสังเกตการณ์)", "Tự nâng cấp công trình (hàng rào, cổng, hàng rào điện, tháp canh)", "Автоулучшение построек (забор, ворота, электроограда, вышка)", "自动升级建筑（围栏、大门、电栅栏、瞭望塔）" },
    ["Auto Deconstruct Low-HP Structures"] = { "Bongkar Otomatis Bangunan HP Rendah", "รื้อสิ่งก่อสร้างเลือดต่ำอัตโนมัติ", "Tự phá công trình máu thấp", "Автоснос построек с низким HP", "自动拆除低生命值建筑" },
    ["Deconstruct HP Threshold (%)"] = { "Batas HP Pembongkaran (%)", "ระดับ HP ที่รื้อ (%)", "Ngưỡng HP để phá (%)", "Порог HP для сноса (%)", "拆除生命阈值 (%)" },
    ["Workbench"] = { "Meja Kerja", "โต๊ะคราฟต์", "Bàn chế tạo", "Верстак", "工作台" },
    ["Remote Workbench Crafting (Levels 1 - 4)"] = { "Crafting Meja Kerja Jarak Jauh (Level 1 - 4)", "คราฟต์โต๊ะคราฟต์ระยะไกล (เลเวล 1 - 4)", "Chế tạo bàn từ xa (cấp 1 - 4)", "Удалённый крафт на верстаке (уровни 1 - 4)", "远程工作台制作（1 - 4 级）" },
    ["Auto Upgrade Workbench (Level 1 -> 4)"] = { "Upgrade Meja Kerja Otomatis (Level 1 -> 4)", "อัปเกรดโต๊ะคราฟต์อัตโนมัติ (เลเวล 1 -> 4)", "Tự nâng cấp bàn chế tạo (cấp 1 -> 4)", "Автоулучшение верстака (уровень 1 -> 4)", "自动升级工作台（1 级 -> 4 级）" },
    ["Open Workbench Crafting Menu Anywhere"] = { "Buka Menu Crafting Meja Kerja di Mana Saja", "เปิดเมนูคราฟต์โต๊ะได้ทุกที่", "Mở menu chế tạo ở bất cứ đâu", "Открыть меню крафта верстака где угодно", "随处打开工作台制作菜单" },
    ["Upgrade Crafting Table Now"] = { "Upgrade Meja Crafting Sekarang", "อัปเกรดโต๊ะคราฟต์ทันที", "Nâng cấp bàn chế tạo ngay", "Улучшить верстак сейчас", "立即升级制作台" },
    ["Select Structure / Tool to Craft"] = { "Pilih Bangunan / Alat untuk Dibuat", "เลือกสิ่งก่อสร้าง / เครื่องมือที่จะคราฟต์", "Chọn công trình / dụng cụ cần chế tạo", "Выберите постройку / инструмент для крафта", "选择要制作的建筑/工具" },
    ["Craft Selected Item via Remote"] = { "Craft Item Terpilih via Remote", "คราฟต์ไอเทมที่เลือกผ่าน Remote", "Chế vật phẩm đã chọn qua Remote", "Создать выбранный предмет через Remote", "通过 Remote 制作所选物品" },
    ["Ammo & Merchant"] = { "Amunisi & Pedagang", "กระสุนและพ่อค้า", "Đạn & thương nhân", "Патроны и торговец", "弹药与商人" },
    ["Auto Craft Ammo (Near Ammo Crate) & Merchant"] = { "Craft Amunisi Otomatis (Dekat Peti Amunisi) & Pedagang", "คราฟต์กระสุนอัตโนมัติ (ใกล้กล่องกระสุน) และพ่อค้า", "Tự chế đạn (gần rương đạn) & thương nhân", "Автокрафт патронов (у ящика с патронами) и торговец", "自动制作弹药（靠近弹药箱）与商人" },
    ["Auto Craft Ammo When Near Crate (Auto Craft Ammo)"] = { "Craft Amunisi Otomatis Saat Dekat Peti (Auto Craft Ammo)", "คราฟต์กระสุนอัตโนมัติเมื่ออยู่ใกล้กล่อง (Auto Craft Ammo)", "Tự chế đạn khi ở gần rương (Auto Craft Ammo)", "Автокрафт патронов возле ящика (Auto Craft Ammo)", "靠近弹药箱时自动制作弹药 (Auto Craft Ammo)" },
    ["Custom Max Ammo Cap (1 - 100k)"] = { "Batas Amunisi Maksimum Kustom (1 - 100k)", "กำหนดเพดานกระสุนสูงสุดเอง (1 - 100k)", "Giới hạn đạn tối đa tùy chỉnh (1 - 100k)", "Свой макс. запас патронов (1 - 100k)", "自定义弹药上限（1 - 100k）" },
    ["Craft Ammo Now (Near Ammo Crate)"] = { "Craft Amunisi Sekarang (Dekat Peti Amunisi)", "คราฟต์กระสุนทันที (ใกล้กล่องกระสุน)", "Chế đạn ngay (gần rương đạn)", "Создать патроны сейчас (у ящика с патронами)", "立即制作弹药（靠近弹药箱）" },
    ["Drop Minimum Stack of Selected Ammo"] = { "Jatuhkan Tumpukan Minimum Amunisi Terpilih", "ทิ้งกระสุนที่เลือกขั้นต่ำหนึ่งกอง", "Thả stack tối thiểu của loại đạn đã chọn", "Выбросить минимальную пачку выбранных патронов", "丢弃所选弹药的最小堆叠" },
    ["Auto Buy Available Merchant Items (Zombie Skulls)"] = { "Beli Item Pedagang Otomatis (Tengkorak Zombie)", "ซื้อไอเทมพ่อค้าที่มีอัตโนมัติ (กะโหลกซอมบี้)", "Tự mua vật phẩm thương nhân đang có (Sọ zombie)", "Автопокупка доступных товаров торговца (черепа зомби)", "自动购买商人可售物品（僵尸头骨）" },
    ["Open / Refresh Merchant Shop Anywhere"] = { "Buka / Segarkan Toko Pedagang di Mana Saja", "เปิด / รีเฟรชร้านพ่อค้าได้ทุกที่", "Mở / làm mới cửa hàng thương nhân ở mọi nơi", "Открыть / обновить магазин торговца где угодно", "随处打开/刷新商人商店" },
    ["ESP"] = { "ESP", "ESP", "ESP", "ESP", "ESP" },
    ["Comprehensive ESP Controls & Visual Radar"] = { "Kontrol ESP Lengkap & Radar Visual", "การควบคุม ESP ครบชุดและเรดาร์ภาพ", "Điều khiển ESP toàn diện & radar trực quan", "Полное управление ESP и визуальный радар", "完整 ESP 控制与可视雷达" },
    ["Enable Master ESP (Chams + 3D Information Tags)"] = { "Aktifkan ESP Utama (Chams + Tag Informasi 3D)", "เปิด ESP หลัก (Chams + แท็กข้อมูล 3D)", "Bật ESP chính (Chams + thẻ thông tin 3D)", "Включить главный ESP (Chams + 3D-метки)", "启用主 ESP（Chams + 3D 信息标签）" },
    ["In-Game Map POI ESP (Plot POI Icons on Game Map)"] = { "ESP POI Peta Dalam Game (Tampilkan Ikon POI di Peta Game)", "ESP จุดสนใจบนแผนที่ในเกม (แสดงไอคอนจุดสนใจบนแผนที่เกม)", "ESP điểm POI trên bản đồ game (vẽ biểu tượng POI lên bản đồ)", "ESP POI на карте игры (значки POI на игровой карте)", "游戏内地图 POI ESP（在游戏地图上标出 POI 图标）" },
    ["Show Entity Names"] = { "Tampilkan Nama Entitas", "แสดงชื่อเอนทิตี", "Hiện tên thực thể", "Показывать имена объектов", "显示实体名称" },
    ["Show Distance (Studs / Meters)"] = { "Tampilkan Jarak (Studs / Meter)", "แสดงระยะทาง (Studs / เมตร)", "Hiện khoảng cách (Studs / mét)", "Показывать расстояние (Studs / метры)", "显示距离（Studs / 米）" },
    ["Show Health Bars & HP Text (Mobs & Players)"] = { "Tampilkan Bar Darah & Teks HP (Mob & Pemain)", "แสดงหลอดเลือดและตัวเลข HP (มอนสเตอร์และผู้เล่น)", "Hiện thanh máu & số HP (quái & người chơi)", "Показывать полоски и текст HP (мобы и игроки)", "显示血条与 HP 文字（怪物与玩家）" },
    ["Show Item Tiers & Extra Info (Guns, Ammo, Food)"] = { "Tampilkan Tier Item & Info Tambahan (Senjata, Amunisi, Makanan)", "แสดงระดับไอเทมและข้อมูลเพิ่มเติม (ปืน กระสุน อาหาร)", "Hiện cấp vật phẩm & thông tin thêm (súng, đạn, đồ ăn)", "Показывать тиры предметов и доп. информацию (оружие, патроны, еда)", "显示物品等级与额外信息（枪、弹药、食物）" },
    ["Enable 3D Chams / Highlight"] = { "Aktifkan Chams 3D / Highlight", "เปิด Chams / ไฮไลต์ 3D", "Bật Chams 3D / highlight", "Включить 3D Chams / подсветку", "启用 3D Chams / 高亮" },
    ["Outline Only Mode (Highlight item, mob, structure outlines)"] = { "Mode Garis Tepi Saja (Sorot garis tepi item, mob, bangunan)", "โหมดเฉพาะเส้นขอบ (ไฮไลต์เส้นขอบไอเทม มอนสเตอร์ สิ่งก่อสร้าง)", "Chế độ chỉ viền (viền vật phẩm, quái, công trình)", "Режим только контуров (контуры предметов, мобов, построек)", "仅轮廓模式（高亮物品、怪物、建筑轮廓）" },
    ["Clean Color-Only Mode (Hide 3D Tags / Text)"] = { "Mode Warna Bersih (Sembunyikan Tag 3D / Teks)", "โหมดสีล้วนแบบสะอาด (ซ่อนแท็ก 3D / ข้อความ)", "Chế độ chỉ màu gọn (ẩn thẻ 3D / chữ)", "Чистый режим только цвета (скрыть 3D-метки / текст)", "纯色简洁模式（隐藏 3D 标签/文字）" },
    ["ESP Max Distance (Studs)"] = { "Jarak Maksimum ESP (Studs)", "ระยะสูงสุด ESP (Studs)", "Khoảng cách tối đa ESP (Studs)", "Макс. дистанция ESP (Studs)", "ESP 最大距离（Studs）" },
    ["Item Outline Highlight Proximity Range (Studs)"] = { "Jangkauan Dekat Highlight Garis Tepi Item (Studs)", "ระยะใกล้สำหรับไฮไลต์เส้นขอบไอเทม (Studs)", "Tầm gần highlight viền vật phẩm (Studs)", "Радиус подсветки контуров предметов (Studs)", "物品轮廓高亮近距范围（Studs）" },
    ["Max Visible 3D Tags (Up to 250 Entities)"] = { "Maks Tag 3D Terlihat (Hingga 250 Entitas)", "แท็ก 3D ที่แสดงได้สูงสุด (สูงสุด 250 เอนทิตี)", "Số thẻ 3D hiển thị tối đa (đến 250 thực thể)", "Макс. видимых 3D-меток (до 250 объектов)", "最多可见 3D 标签（最高 250 个实体）" },
    ["Max 3D Chams Highlights (Engine Cap: 30)"] = { "Maks Highlight Chams 3D (Batas Engine: 30)", "ไฮไลต์ Chams 3D สูงสุด (ขีดจำกัดเอนจิน: 30)", "Số highlight Chams 3D tối đa (giới hạn engine: 30)", "Макс. подсветок 3D Chams (лимит движка: 30)", "最多 3D Chams 高亮（引擎上限：30）" },
    ["Tag Text Size"] = { "Ukuran Teks Tag", "ขนาดข้อความแท็ก", "Cỡ chữ thẻ", "Размер текста меток", "标签文字大小" },
    ["Chams Fill Transparency"] = { "Transparansi Isi Chams", "ความโปร่งใสของสีเติม Chams", "Độ trong suốt phần tô Chams", "Прозрачность заливки Chams", "Chams 填充透明度" },
    ["Chams Outline Transparency"] = { "Transparansi Garis Tepi Chams", "ความโปร่งใสของเส้นขอบ Chams", "Độ trong suốt viền Chams", "Прозрачность контура Chams", "Chams 轮廓透明度" },
    ["Filters"] = { "Filter", "ตัวกรอง", "Bộ lọc", "Фильтры", "筛选" },
    ["Target Entity Filters"] = { "Filter Entitas Target", "ตัวกรองเอนทิตีเป้าหมาย", "Bộ lọc thực thể mục tiêu", "Фильтры целевых объектов", "目标实体筛选" },
    ["Zombies, Bosses, Bloaters & Specials"] = { "Zombie, Boss, Bloater & Spesial", "ซอมบี้ บอส Bloater และตัวพิเศษ", "Zombie, Boss, Bloater & đặc biệt", "Зомби, боссы, Bloater и особые", "僵尸、Boss、Bloater 与特殊怪" },
    ["Dropped Items & Weapons (All 12 Categories)"] = { "Item & Senjata Jatuh (Semua 12 Kategori)", "ไอเทมและอาวุธที่ตกพื้น (ทั้ง 12 หมวด)", "Vật phẩm & vũ khí rơi (cả 12 loại)", "Выпавшие предметы и оружие (все 12 категорий)", "掉落物品与武器（全部 12 类）" },
    ["Unopened Supply Crates (Crate ESP - Infinite Distance)"] = { "Peti Suplai Belum Dibuka (ESP Peti - Jarak Tak Terbatas)", "กล่องเสบียงที่ยังไม่เปิด (ESP กล่อง - ระยะไม่จำกัด)", "Rương tiếp tế chưa mở (ESP rương - khoảng cách vô hạn)", "Неоткрытые ящики с припасами (ESP ящиков - без ограничения дальности)", "未开启的补给箱（箱子 ESP - 无限距离）" },
    ["Power Plants & Radio Tower Objectives (Escape Plan)"] = { "Pembangkit Listrik & Objektif Menara Radio (Rencana Kabur)", "โรงไฟฟ้าและเป้าหมายหอวิทยุ (แผนหลบหนี)", "Nhà máy điện & mục tiêu tháp radio (kế hoạch thoát)", "Электростанции и цели радиовышки (план побега)", "发电厂与无线电塔目标（逃生计划）" },
    ["Base Generator, Shredder, Scrap Piles & Barrels"] = { "Generator Base, Shredder, Tumpukan Scrap & Tong", "เครื่องปั่นไฟฐาน Shredder กองเศษเหล็ก และถัง", "Máy phát căn cứ, Shredder, đống phế liệu & thùng", "Генератор базы, Shredder, кучи лома и бочки", "基地发电机、粉碎机、废料堆与木桶" },
    ["Teammates & Downed Players (Revive Alert)"] = { "Rekan Tim & Pemain Tumbang (Peringatan Revive)", "เพื่อนร่วมทีมและผู้เล่นที่ล้ม (แจ้งเตือนชุบชีวิต)", "Đồng đội & người chơi gục (cảnh báo cứu)", "Союзники и павшие игроки (оповещение о воскрешении)", "队友与倒地玩家（救援提醒）" },
    ["Landmarks"] = { "Landmark", "จุดสังเกต", "Địa danh", "Ориентиры", "地标" },
    ["Raid & Special Event Landmarks ESP (Infinite Range & Highlight)"] = { "ESP Landmark Raid & Event Spesial (Jarak Tak Terbatas & Highlight)", "ESP จุดสังเกตเรดและอีเวนต์พิเศษ (ระยะไม่จำกัดและไฮไลต์)", "ESP địa danh Raid & sự kiện đặc biệt (tầm vô hạn & highlight)", "ESP ориентиров рейдов и особых событий (без ограничения дальности, с подсветкой)", "突袭与特殊活动地标 ESP（无限范围与高亮）" },
    ["[RAID] Nuclear Reactor (Power Plant & The Experiment)"] = { "[RAID] Reaktor Nuklir (Pembangkit & The Experiment)", "[RAID] เตาปฏิกรณ์นิวเคลียร์ (โรงไฟฟ้าและ The Experiment)", "[RAID] Lò phản ứng hạt nhân (nhà máy điện & The Experiment)", "[RAID] Ядерный реактор (электростанция и The Experiment)", "[突袭] 核反应堆（发电厂与 The Experiment）" },
    ["[RAID] Abandoned Nuclear Reactor / Ruins"] = { "[RAID] Reaktor Nuklir Terbengkalai / Reruntuhan", "[RAID] เตาปฏิกรณ์นิวเคลียร์ร้าง / ซากปรักหักพัง", "[RAID] Lò phản ứng hạt nhân bỏ hoang / tàn tích", "[RAID] Заброшенный ядерный реактор / руины", "[突袭] 废弃核反应堆/废墟" },
    ["[RAID] Military Base & Lab (Exterminator Boss)"] = { "[RAID] Markas Militer & Lab (Boss Exterminator)", "[RAID] ฐานทัพและห้องแล็บ (บอส Exterminator)", "[RAID] Căn cứ quân sự & phòng thí nghiệm (Boss Exterminator)", "[RAID] Военная база и лаборатория (босс Exterminator)", "[突袭] 军事基地与实验室（Exterminator Boss）" },
    ["[SPECIAL] Weapon Upgrader (Pack-A-Punch)"] = { "[SPESIAL] Weapon Upgrader (Pack-A-Punch)", "[พิเศษ] Weapon Upgrader (Pack-A-Punch)", "[ĐẶC BIỆT] Weapon Upgrader (Pack-A-Punch)", "[ОСОБОЕ] Weapon Upgrader (Pack-A-Punch)", "[特殊] 武器升级机 (Pack-A-Punch)" },
    ["[RAID] Ancient Tomb, Mansion, Bunker & Alien Cave"] = { "[RAID] Makam Kuno, Rumah Besar, Bunker & Gua Alien", "[RAID] สุสานโบราณ คฤหาสน์ บังเกอร์ และถ้ำเอเลี่ยน", "[RAID] Lăng mộ cổ, biệt thự, hầm trú ẩn & hang người ngoài hành tinh", "[RAID] Древняя гробница, особняк, бункер и пещера пришельцев", "[突袭] 古墓、庄园、地堡与外星洞穴" },
    ["[EVENT] Halloween Event (Cauldron, Pumpkin & Dullahan)"] = { "[EVENT] Event Halloween (Kuali, Labu & Dullahan)", "[อีเวนต์] อีเวนต์ฮาโลวีน (หม้อต้ม ฟักทอง และ Dullahan)", "[SỰ KIỆN] Sự kiện Halloween (vạc, bí ngô & Dullahan)", "[СОБЫТИЕ] Хэллоуин (котёл, тыква и Dullahan)", "[活动] 万圣节活动（大锅、南瓜与 Dullahan）" },
    ["World"] = { "Dunia", "โลก", "Thế giới", "Мир", "世界" },
    ["Environment, Lighting & Performance"] = { "Lingkungan, Pencahayaan & Performa", "สภาพแวดล้อม แสง และประสิทธิภาพ", "Môi trường, ánh sáng & hiệu năng", "Окружение, освещение и производительность", "环境、光照与性能" },
    ["Fullbright (Clear Day Lighting at Night)"] = { "Fullbright (Terang Siang Hari Saat Malam)", "Fullbright (แสงสว่างแบบกลางวันในตอนกลางคืน)", "Fullbright (sáng như ban ngày vào ban đêm)", "Fullbright (дневное освещение ночью)", "Fullbright（夜间显示白天光照）" },
    ["No Fog / Clear Atmosphere"] = { "Tanpa Kabut / Atmosfer Jernih", "ไม่มีหมอก / บรรยากาศใส", "Không sương mù / bầu không khí trong", "Без тумана / чистая атмосфера", "无雾 / 清晰大气" },
    ["Remove Screen Overlays (Poison Fog, Radiation, Low HP)"] = { "Hapus Overlay Layar (Kabut Racun, Radiasi, HP Rendah)", "ลบเอฟเฟกต์ทับหน้าจอ (หมอกพิษ รังสี เลือดต่ำ)", "Xóa lớp phủ màn hình (sương độc, phóng xạ, máu thấp)", "Убрать эффекты экрана (ядовитый туман, радиация, низкое HP)", "移除屏幕覆盖效果（毒雾、辐射、低血量）" },
    ["Auto Skip All Cutscenes (Intro, BloodMoon, Bosses)"] = { "Lewati Semua Cutscene Otomatis (Intro, BloodMoon, Boss)", "ข้ามคัตซีนทั้งหมดอัตโนมัติ (อินโทร BloodMoon บอส)", "Tự bỏ qua mọi cutscene (intro, BloodMoon, Boss)", "Автопропуск всех роликов (интро, BloodMoon, боссы)", "自动跳过所有过场动画（开场、BloodMoon、Boss）" },
    ["FPS Boost (Hide Decorations & Weather Lag)"] = { "FPS Boost (Sembunyikan Dekorasi & Lag Cuaca)", "เพิ่ม FPS (ซ่อนของตกแต่งและลดแลคจากสภาพอากาศ)", "Tăng FPS (ẩn đồ trang trí & giảm lag thời tiết)", "Буст FPS (скрыть декор и лаги от погоды)", "FPS 提升（隐藏装饰与天气卡顿）" },
    ["Movement"] = { "Gerakan", "การเคลื่อนที่", "Di chuyển", "Движение", "移动" },
    ["Infinite Jump"] = { "Lompat Tak Terbatas", "กระโดดไม่จำกัด", "Nhảy vô hạn", "Бесконечный прыжок", "无限跳跃" },
    ["Base Return"] = { "Kembali ke Base", "กลับฐาน", "Về căn cứ", "Возврат на базу", "返回基地" },
    ["Teleport to Base (Void Fall Anti-Cheat Bypass)"] = { "Teleport ke Base (Jatuh ke Void, Hindari Anti-Cheat)", "เทเลพอร์ตกลับฐาน (ตกโวยด์ เลี่ยง Anti-Cheat)", "Dịch chuyển về căn cứ (rơi Void, né Anti-Cheat)", "Телепорт на базу (падение в Void, обход античита)", "传送回基地（坠入虚空，规避反作弊）" },
    ["Teleport to Base (Slow Void Fall) [Key L]"] = { "Teleport ke Base (Jatuh Pelan ke Void) [Tombol L]", "เทเลพอร์ตกลับฐาน (ค่อย ๆ ตกโวยด์) [ปุ่ม L]", "Dịch chuyển về căn cứ (rơi Void từ từ) [Phím L]", "Телепорт на базу (медленное падение в Void) [Клавиша L]", "传送回基地（缓慢坠入虚空）[L 键]" },
    ["Enable Base Hotkey (Keybind L)"] = { "Aktifkan Hotkey Base (Tombol L)", "เปิดคีย์ลัดกลับฐาน (ปุ่ม L)", "Bật phím tắt về căn cứ (phím L)", "Включить горячую клавишу базы (клавиша L)", "启用回基地快捷键（L 键）" },
    ["Void Fall Speed (Studs/Tick)"] = { "Kecepatan Jatuh ke Void (Studs/Tick)", "ความเร็วการตกโวยด์ (Studs/Tick)", "Tốc độ rơi vào Void (Studs/Tick)", "Скорость падения в Void (Studs/Tick)", "坠入虚空速度（Studs/Tick）" },
    ["Auto Return to Base at Night / Poison Fog"] = { "Kembali ke Base Otomatis Saat Malam / Kabut Racun", "กลับฐานอัตโนมัติเมื่อกลางคืน / หมอกพิษ", "Tự về căn cứ khi trời tối / sương độc", "Автовозврат на базу ночью / в ядовитом тумане", "夜晚/毒雾时自动返回基地" },
    ["Auto Return to Base at Critical HP (< 25% HP)"] = { "Kembali ke Base Otomatis Saat HP Kritis (< 25% HP)", "กลับฐานอัตโนมัติเมื่อเลือดวิกฤต (< 25% HP)", "Tự về căn cứ khi máu nguy kịch (< 25% HP)", "Автовозврат на базу при критическом HP (< 25% HP)", "生命危急时自动返回基地（< 25% HP）" },
    ["How it works: Press L or tap the button to disable collisions and slowly fall into the void so the game pulls you back to Base without triggering Knightmare Anti-Cheat!"] = { "Cara kerja: Tekan L atau ketuk tombol untuk menonaktifkan tabrakan dan jatuh perlahan ke void agar game menarikmu kembali ke Base tanpa memicu Knightmare Anti-Cheat!", "วิธีทำงาน: กด L หรือแตะปุ่มเพื่อปิดการชนและค่อย ๆ ตกลงโวยด์ เกมจะดึงคุณกลับฐานโดยไม่กระตุ้น Knightmare Anti-Cheat!", "Cơ chế: Bấm phím L hoặc nút để tắt va chạm và rơi từ từ xuống void để game kéo bạn về căn cứ mà không kích hoạt Knightmare Anti-Cheat!", "Принцип работы: нажмите L или кнопку — столкновения отключаются, вы медленно падаете в void, и игра возвращает вас на базу, не вызывая Knightmare Anti-Cheat!", "原理：按 L 键或点击按钮会关闭碰撞并缓缓坠入虚空，游戏随即将你拉回基地，不会触发 Knightmare 反作弊！" },
}

-- Detect default language from the Roblox locale (first run only)
local function DetectLocale()
    local ok, loc = pcall(function()
        return game:GetService("LocalizationService").RobloxLocaleId
    end)
    loc = ok and tostring(loc or ""):lower() or ""
    local prefix = loc:match("^(%a+)") or ""
    if COL[prefix] then return prefix end
    return "en"
end

local function IsValid(code)
    return code == "en" or COL[code] ~= nil
end

local Bindings = {}
local Listeners = {}

Lang.Code = IsValid(Config.Language) and Config.Language or DetectLocale()
Config.Language = Lang.Code

-- Translate an English key
function Lang.T(key)
    key = tostring(key or "")
    if Lang.Code == "en" then return key end
    local row = DICT[key]
    local col = COL[Lang.Code]
    return (row and col and row[col]) or key
end

-- Translate a format template and apply the arguments
function Lang.F(key, ...)
    local ok, res = pcall(string.format, Lang.T(key), ...)
    if ok then return res end
    local ok2, res2 = pcall(string.format, tostring(key), ...)
    return ok2 and res2 or tostring(key)
end

-- Register a callback that re-applies translated text; runs it once right away
function Lang.Register(fn)
    table.insert(Bindings, fn)
    pcall(fn)
    return fn
end

function Lang.OnChange(fn)
    table.insert(Listeners, fn)
end

function Lang.Set(code, silent)
    if not IsValid(code) then return false end
    Lang.Code = code
    Config.Language = code
    for _, fn in ipairs(Bindings) do pcall(fn) end
    for _, fn in ipairs(Listeners) do pcall(fn, code) end
    if not silent and Hub.ScheduleAutoSave then pcall(Hub.ScheduleAutoSave) end
    return true
end

function Lang.Clear()
    table.clear(Bindings)
    table.clear(Listeners)
end

Hub.Lang = Lang
return Hub
