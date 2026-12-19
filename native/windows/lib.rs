mod abi;

use serde_json::{json, Value};
use std::{
    sync::{
        mpsc::{self, Receiver, TryRecvError},
        Mutex,
    },
    time::Instant,
};
type Reply = Result<Value, String>;
struct Job {
    id: String,
    start: Instant,
    rx: Receiver<Reply>,
}
static JOB: Mutex<Option<Job>> = Mutex::new(None);
fn dispatch(op: &str, p: &Value) -> Reply {
    let mut slot = JOB.lock().map_err(|_| "worker unavailable")?;
    if op == "poll" {
        let job = slot
            .as_ref()
            .filter(|j| p["request"] == j.id)
            .ok_or("unknown request")?;
        let result = match job.rx.try_recv() {
            Ok(v) => v.map(|v| json!({"done":true,"value":v})),
            Err(TryRecvError::Empty) if job.start.elapsed().as_secs() < 600 => {
                return Ok(json!({"done":false}))
            }
            _ => Err("worker interrupted or timed out".into()),
        };
        *slot = None;
        return result;
    }
    if slot
        .as_ref()
        .is_some_and(|j| j.start.elapsed().as_secs() < 600)
    {
        return Err("busy".into());
    }
    static NEXT: std::sync::atomic::AtomicU64 = std::sync::atomic::AtomicU64::new(1);
    let id = NEXT
        .fetch_add(1, std::sync::atomic::Ordering::Relaxed)
        .to_string();
    let (tx, rx) = mpsc::channel();
    let op = op.to_owned();
    let p = p.clone();
    std::thread::Builder::new()
        .spawn(move || {
            let _ = tx.send(perform(&op, &p).map_err(|e| e.to_string()));
        })
        .map_err(|_| "cannot spawn worker")?;
    *slot = Some(Job {
        id: id.clone(),
        rx,
        start: Instant::now(),
    });
    Ok(json!({"request":id}))
}
type Outcome<T = Value> = Result<T, Box<dyn std::error::Error>>;

use windows::{
    core::HSTRING, Data::Xml::Dom::XmlDocument, Foundation::Metadata::ApiInformation,
    Win32::System::WinRT::*, UI::Notifications::*,
};
fn escape(s: &str) -> String {
    s.replace('&', "&amp;")
        .replace('<', "&lt;")
        .replace('>', "&gt;")
}
fn perform(op: &str, p: &Value) -> Outcome {
    if op == "pin" {
        return Ok(json!(false));
    }
    if op != "update" {
        return Err("invalid operation".into());
    }
    let title = p["title"]
        .as_str()
        .filter(|s| !s.trim().is_empty() && s.len() <= 120)
        .ok_or("invalid title")?;
    let body = p["body"]
        .as_str()
        .filter(|s| s.len() <= 1024)
        .ok_or("invalid body")?;
    unsafe {
        RoInitialize(RO_INIT_MULTITHREADED)?;
    }
    struct Guard;
    impl Drop for Guard {
        fn drop(&mut self) {
            unsafe { RoUninitialize() }
        }
    }
    let _g = Guard;
    if !ApiInformation::IsTypePresent(&HSTRING::from("Windows.UI.Notifications.TileUpdateManager"))?
    {
        return Err("tiles unavailable".into());
    }
    let doc = XmlDocument::new()?;
    doc.LoadXml(&HSTRING::from(format!("<tile><visual><binding template=\"TileMedium\"><text hint-style=\"subtitle\">{}</text><text hint-wrap=\"true\">{}</text></binding></visual></tile>",escape(title),escape(body))))?;
    let updater = TileUpdateManager::CreateTileUpdaterForApplication()?;
    if updater.Setting()? != NotificationSetting::Enabled {
        return Err("notifications disabled".into());
    }
    updater.Update(&TileNotification::CreateTileNotification(&doc)?)?;
    Ok(json!(true))
}
