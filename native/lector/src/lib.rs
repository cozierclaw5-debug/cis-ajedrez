//! Lector de jugadas por cámara, como funciones C. Todas las coordenadas van en píxeles del video.
//! Ciclo por fotograma: lector_reloj, lector_recorte, pasar el modelo por ese recorte, lector_leer(repetido = 0).
//! Si devuelve 2, pasar el modelo otra vez por el recorte de `salida` y llamar de nuevo con repetido = 1.
use chesscam_core::fit::{Roi, good_fit};
use chesscam_core::board::Color;
use chesscam_core::session::{Detection, Event, GameChange, Session, SessionOptions, Step};
use std::ffi::{CStr, CString, c_char};

pub struct Lector { s: Session, texto: CString }

unsafe fn texto<'a>(p: *const c_char) -> &'a str { if p.is_null() { "" } else { unsafe { CStr::from_ptr(p) }.to_str().unwrap_or("") } }

/// `fen` vacío: posición inicial. `lado`: -1 anota la partida entera; 0 blancas o 1 negras lee solo las jugadas de ese lado
/// (las de Nieve se ponen con lector_poner). Nulo si el FEN no vale.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn lector_nuevo(fen: *const c_char, lado: i32) -> *mut Lector {
    let f = unsafe { texto(fen) };
    let mut o = SessionOptions { play: lado >= 0, color: match lado { 0 => Some(Color::White), 1 => Some(Color::Black), _ => None }, ..Default::default() };
    if !f.is_empty() { o.start = f.to_string(); }
    match Session::new(&o) {
        Ok(mut s) => { s.start(); Box::into_raw(Box::new(Lector { s, texto: CString::default() })) }
        Err(_) => std::ptr::null_mut(),
    }
}
#[unsafe(no_mangle)]
pub unsafe extern "C" fn lector_cerrar(l: *mut Lector) { if !l.is_null() { drop(unsafe { Box::from_raw(l) }); } }
/// Milisegundos de un reloj que solo avanza.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn lector_reloj(l: *mut Lector, ms: f64) { unsafe { &mut *l }.s.tick(ms, 1.0); }
/// Escribe x, y, ancho y alto. 0 si hay que leer el fotograma entero.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn lector_recorte(l: *mut Lector, salida: *mut f64) -> i32 {
    match unsafe { &*l }.s.crop() { Some(r) => { unsafe { pon(salida, &[r.x, r.y, r.width, r.height]) }; 1 } None => 0 }
}
unsafe fn pon(p: *mut f64, v: &[f64]) { unsafe { std::slice::from_raw_parts_mut(p, v.len()) }.copy_from_slice(v); }

/// `probs` 64x13, `centros` 64x2 y `lugares` 64x3 son las salidas del modelo para `recorte` (x, y, ancho, alto).
/// `salida` (13 números): 0-7 esquinas a8, h8, h1, a1 si hay tablero; 8 = 1 si el tablero se ve con seguridad; 9-12 recorte a releer.
/// Devuelve 0 sin novedad, 1 cambió la partida, 2 releer, -1 lectura descartada.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn lector_leer(l: *mut Lector, probs: *const f32, centros: *const f32, lugares: *const f32, recorte: *const f64,
    ancho: f64, alto: f64, repetido: i32, salida: *mut f64) -> i32 {
    let s = &mut unsafe { &mut *l }.s;
    let (p, c, u, r) = unsafe { (std::slice::from_raw_parts(probs, 832), std::slice::from_raw_parts(centros, 128),
        std::slice::from_raw_parts(lugares, 192), std::slice::from_raw_parts(recorte, 4)) };
    let d = Detection::from_outputs(p, Some(c), Some(u), Roi { x: r[0], y: r[1], width: r[2], height: r[3] });
    let mut v = [0.0; 13];
    if let Some(f) = &d.fit {
        for (i, e) in f.corners.iter().enumerate() { v[2 * i] = e[0]; v[2 * i + 1] = e[1]; }
        v[8] = f64::from(u8::from(good_fit(Some(f))));
    }
    let e = s.epoch();
    let paso = if repetido != 0 { s.on_reread(e, &d, ancho, alto) } else { s.on_read(e, &d, ancho, alto) };
    let cod = match paso {
        Step::ReadAgain(r) => { v[9..].copy_from_slice(&[r.x, r.y, r.width, r.height]); 2 }
        Step::Read(ev) => i32::from(ev.iter().any(|x| matches!(x, Event::Update(_)))),
        _ => -1,
    };
    unsafe { pon(salida, &v) };
    cod
}
/// "FEN|jugadas". El texto vale hasta la siguiente llamada; no se libera.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn lector_partida(l: *mut Lector) -> *const c_char {
    let l = unsafe { &mut *l }; let g = l.s.game();
    l.texto = CString::new(format!("{}|{}", g.fen, g.moves)).unwrap_or_default(); l.texto.as_ptr()
}
/// Fija las jugadas ("1. e4 e5 2. Nf3"): tras la de Nieve, o para corregir a mano. 1 si cambió, 0 si no, -1 si no vale.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn lector_poner(l: *mut Lector, jugadas: *const c_char, de_nieve: i32) -> i32 {
    let m = unsafe { texto(jugadas) }.to_string();
    unsafe { &mut *l }.s.set_game(GameChange { moves: m, from_opponent: de_nieve != 0, ..Default::default() }).map_or(-1, i32::from)
}
