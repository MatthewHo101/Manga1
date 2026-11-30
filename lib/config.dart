// ignore_for_file: constant_identifier_names, non_constant_identifier_names

// app metadata
const APP_NAME = 'Manhuagui';
const APP_VERSION = '1.3.2';
const APP_LEGALESE = 'Copyright © 2020-2023 AoiHosizora';
const APP_DESCRIPTION = //
    '第三方漫畫櫃 ($WEB_HOMEPAGE_URL) 安卓客戶端，使用 Flutter 開發，當前版本為 $APP_VERSION。\n'
    '\n'
    '開發者: GitHub @Aoi-hosizora (青いほしぞら) <aoihosizora@hotmail.com>\n'
    '\n'
    '本應用僅供學習使用，客戶端和服務端程式碼完全開源，僅供非商業用途。\n'
    '\n'
    '本應用與漫畫櫃內容提供方無任何關係，若有問題，請發郵件或 Issue 聯絡。';

// data and related
const ASSETS_PREFIX = 'lib/assets/';
// The original database stores the device-local library under an empty username.
const LOCAL_LIBRARY = '';
const DB_NAME = 'db_manhuagui';
const DL_NTFC_ID = 'com.aoihosizora.manhuagui:download';
const DL_NTFC_NAME = '漫畫下載通知';
const DL_NTFC_DESCRIPTION = '顯示當前的漫畫下載進度';
const LOG_CONSOLE_BUFFER = 200;

// network timeout
const CONNECT_TIMEOUT = 8000; // 8.0s (local -> my server)
const SEND_TIMEOUT = 8000; // 8.0s (local -> my server)
const RECEIVE_TIMEOUT = 10000; // 10.0s (my server -> manhuagui server -> my server -> local)
const DOWNLOAD_HEAD_TIMEOUT = 5000; // 5.0s (local -> manhuagui server -> local)
const DOWNLOAD_IMAGE_TIMEOUT = 12000; // 12.0s (local -> manhuagui server -> local)
const GALLERY_IMAGE_TIMEOUT = 15000; // 15.0s (local -> manhuagui server -> local)
// => LTIMEOUT
final CONNECT_LTIMEOUT = (CONNECT_TIMEOUT * 1.5).toInt();
final SEND_LTIMEOUT = (SEND_TIMEOUT * 1.5).toInt();
final RECEIVE_LTIMEOUT = (RECEIVE_TIMEOUT * 1.5).toInt();
final DOWNLOAD_HEAD_LTIMEOUT = (DOWNLOAD_HEAD_TIMEOUT * 1.5).toInt();
final DOWNLOAD_IMAGE_LTIMEOUT = (DOWNLOAD_IMAGE_TIMEOUT * 1.5).toInt();
final GALLERY_IMAGE_LTIMEOUT = (GALLERY_IMAGE_TIMEOUT * 1.5).toInt();
// => LLTIMEOUT
const CONNECT_LLTIMEOUT = CONNECT_TIMEOUT * 2;
const SEND_LLTIMEOUT = SEND_TIMEOUT * 2;
const RECEIVE_LLTIMEOUT = RECEIVE_TIMEOUT * 2;
const DOWNLOAD_HEAD_LLTIMEOUT = DOWNLOAD_HEAD_TIMEOUT * 2;
const DOWNLOAD_IMAGE_LLTIMEOUT = DOWNLOAD_IMAGE_TIMEOUT * 2;
const GALLERY_IMAGE_LLTIMEOUT = GALLERY_IMAGE_TIMEOUT * 2;

// api related
const BASE_API_URL = 'https://api-manhuagui.aoihosizora.top/v1/';
const BASE_API_PURE_URL = 'https://api-manhuagui.aoihosizora.top/';
const USER_AGENT = 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/87.0.4280.66 Safari/537.36';
const REFERER = 'https://www.manhuagui.com/';
const DEFAULT_USER_AVATAR_URL = 'https://cf.hamreus.com/images/default.png';
const DEFAULT_AUTHOR_COVER_URL = 'https://cf.hamreus.com/zpic/none.jpg';

// website urls
const WEB_HOMEPAGE_URL = 'https://www.manhuagui.com/';
const SOURCE_CODE_URL = 'https://github.com/MatthewHo101/Manga1';
const FEEDBACK_URL = 'https://github.com/MatthewHo101/Manga1/issues';
const RELEASE_URL = 'https://github.com/MatthewHo101/Manga1/releases';
