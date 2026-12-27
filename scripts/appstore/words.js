// Headline and line for each App Store picture, and the banner's words, per language. English is in
// scene2.js and banner.js. Written for each language, not word for word: short lines read best.
export const words = {
  de: { banner: 'Deine Tage,<br><i>festgehalten</i>', heads: [
    ['Tage, die<br><i>bleiben</i>', 'Ein privates Tagebuch für jeden Tag.'], ['Dein Monat<br><i>in Fotos</i>', 'Ein Kalender voller Leben.'],
    ['Nur für<br><i>deine Augen</i>', 'Ende-zu-Ende-verschlüsselt, ohne Werbung.'], ['Wie war<br><i>dein Tag?</i>', 'Ein Tipp vor dem Schlafen.'],
    ['Heute vor<br><i>einem Jahr</i>', 'Schöne Tage kommen zurück.'], ['Ein Tipp,<br><i>und los</i>', 'Worte, Fotos, ein Ort, deine Stimmung.'],
    ['Jeder Ort,<br><i>unvergessen</i>', 'Deine Seiten auf einer Karte.'], ['Ganz<br><i>dein Stil</i>', 'Drei Designs zur Auswahl.']] },
  es: { banner: 'Tus días,<br><i>guardados</i>', heads: [
    ['El diario<br>que <i>perdura</i>', 'Un diario privado para cada día.'], ['Tu mes,<br><i>en fotos</i>', 'Un calendario lleno de tu vida.'],
    ['Solo tú<br><i>puedes leerlo</i>', 'Cifrado de extremo a extremo. Sin anuncios.'], ['¿Cómo fue<br><i>tu día?</i>', 'Un toque antes de dormir.'],
    ['Hoy,<br><i>hace un año</i>', 'Los días felices vuelven a ti.'], ['Un toque<br><i>y a escribir</i>', 'Palabras, fotos, un lugar, tu ánimo.'],
    ['Cada lugar,<br><i>un recuerdo</i>', 'Tus páginas en un mapa.'], ['Hazlo<br><i>tuyo</i>', 'Tres diseños para elegir.']] },
  it: { banner: 'I tuoi giorni,<br><i>custoditi</i>', heads: [
    ['Il diario<br>che <i>resta</i>', 'Un diario privato per ogni giorno.'], ['Il tuo mese,<br><i>in foto</i>', 'Un calendario pieno della tua vita.'],
    ['Lo leggi<br><i>solo tu</i>', 'Crittografia end-to-end. Niente pubblicità.'], ['Com’è andata<br><i>oggi?</i>', 'Un tocco prima di dormire.'],
    ['Oggi,<br><i>un anno fa</i>', 'I giorni belli ritornano.'], ['Un tocco<br><i>per scrivere</i>', 'Parole, foto, un luogo, il tuo umore.'],
    ['Ogni luogo,<br><i>un ricordo</i>', 'Le tue pagine su una mappa.'], ['Fallo<br><i>tuo</i>', 'Tre design tra cui scegliere.']] },
  'pt-BR': { banner: 'Seus dias,<br><i>guardados</i>', heads: [
    ['O diário<br>que <i>fica</i>', 'Um diário privado para cada dia.'], ['Seu mês,<br><i>em fotos</i>', 'Um calendário cheio da sua vida.'],
    ['Só você<br><i>pode ler</i>', 'Criptografia de ponta a ponta. Sem anúncios.'], ['Como foi<br><i>o seu dia?</i>', 'Um toque antes de dormir.'],
    ['Hoje,<br><i>um ano atrás</i>', 'Os dias bons voltam para você.'], ['Um toque<br><i>para escrever</i>', 'Palavras, fotos, um lugar, seu humor.'],
    ['Cada lugar,<br><i>na memória</i>', 'Suas páginas em um mapa.'], ['Do seu<br><i>jeito</i>', 'Três designs para escolher.']] },
  ja: { banner: '日々を、<br>残す', heads: [
    ['ずっと残る<br>日記', '毎日のための、あなただけの日記。'], ['ひと月を、<br>写真で', '暮らしで埋まるカレンダー。'],
    ['読めるのは、<br>あなただけ', 'エンドツーエンドで暗号化。広告なし。'], ['今日は、<br>どんな日？', '寝る前に、ワンタップ。'],
    ['1年前の、<br>今日', 'よい日は、また戻ってくる。'], ['ワンタップで<br>書き始める', '言葉、写真、場所、気分。'],
    ['あの場所も、<br>忘れない', 'あなたのページを地図に。'], ['自分らしく、<br>選ぶ', '3つのデザインから。']] },
};
const query = new URLSearchParams(location.search);
export const pad = query.has('pad'), search = query.has('search'), lang = query.get('lang');
/** Where this language's app screens are. */
export const raw = lang ? `/raw-v2/${lang}` : '/raw-v2';
/** Japanese has no italics and needs its own serif. */
export async function setType() {
  document.documentElement.lang = lang ?? 'en';
  await Promise.all(lang === 'ja' ? [document.fonts.load('10px J', 'あ')] : ['10px S', 'italic 10px S'].map((f) => document.fonts.load(f)));
}
