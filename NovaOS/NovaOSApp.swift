import SwiftUI
import UIKit

// NovaOS para iPhone: interface completa (tela inicial, gaveta, painel, temas) dentro de um app SwiftUI.
// O iOS nao permite trocar a tela inicial do sistema nem listar apps instalados:
// a gaveta usa atalhos (URL schemes) que voce pode editar na lista "catalogo".

struct Atalho: Identifiable {
    let nome: String; let url: String; let simbolo: String; let cor: Color
    var id: String { nome }
}

let catalogo: [Atalho] = [
    Atalho(nome: "Telefone", url: "tel://", simbolo: "phone.fill", cor: .green),
    Atalho(nome: "Mensagens", url: "sms://", simbolo: "message.fill", cor: .green),
    Atalho(nome: "Safari", url: "https://www.apple.com", simbolo: "safari.fill", cor: .blue),
    Atalho(nome: "E-mail", url: "mailto:", simbolo: "envelope.fill", cor: .blue),
    Atalho(nome: "FaceTime", url: "facetime://", simbolo: "video.fill", cor: .green),
    Atalho(nome: "Mapas", url: "maps://", simbolo: "map.fill", cor: .orange),
    Atalho(nome: "Música", url: "music://", simbolo: "music.note", cor: .pink),
    Atalho(nome: "Calendário", url: "calshow://", simbolo: "calendar", cor: .red),
    Atalho(nome: "Lembretes", url: "x-apple-reminderkit://", simbolo: "checklist", cor: .orange),
    Atalho(nome: "Atalhos", url: "shortcuts://", simbolo: "square.stack.3d.up.fill", cor: .purple),
    Atalho(nome: "App Store", url: "itms-apps://", simbolo: "bag.fill", cor: .blue),
    Atalho(nome: "WhatsApp", url: "whatsapp://", simbolo: "bubble.left.fill", cor: .green),
    Atalho(nome: "Instagram", url: "instagram://", simbolo: "camera.fill", cor: .pink),
    Atalho(nome: "YouTube", url: "youtube://", simbolo: "play.rectangle.fill", cor: .red),
    Atalho(nome: "Spotify", url: "spotify://", simbolo: "waveform", cor: .green),
    Atalho(nome: "Telegram", url: "tg://", simbolo: "paperplane.fill", cor: .cyan),
    Atalho(nome: "X", url: "twitter://", simbolo: "xmark", cor: .black),
    Atalho(nome: "TikTok", url: "tiktok://", simbolo: "play.circle.fill", cor: .gray),
    Atalho(nome: "Netflix", url: "nflx://", simbolo: "tv.fill", cor: .red),
    Atalho(nome: "Uber", url: "uber://", simbolo: "car.fill", cor: .black)
]

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 255) / 255, green: Double((hex >> 8) & 255) / 255, blue: Double(hex & 255) / 255)
    }
}

let temas: [(String, [Color])] = [
    ("azul", [Color(hex: 0x0F172A), Color(hex: 0x1E3A8A), Color(hex: 0x1D4ED8)]),
    ("roxo", [Color(hex: 0x1E1033), Color(hex: 0x4C1D95), Color(hex: 0x7C3AED)]),
    ("verde", [Color(hex: 0x052E16), Color(hex: 0x166534), Color(hex: 0x16A34A)]),
    ("noite", [Color(hex: 0x000000), Color(hex: 0x111827), Color(hex: 0x1F2937)]),
    ("por-do-sol", [Color(hex: 0x3B0A45), Color(hex: 0xBE185D), Color(hex: 0xF97316)])
]

func abrir(_ s: String) {
    guard let u = URL(string: s) else { return }
    UIApplication.shared.open(u, options: [:]) { ok in
        if !ok, s.hasPrefix("App-Prefs"), let st = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(st)
        }
    }
}

@main
struct NovaOSApp: App {
    var body: some Scene { WindowGroup { HomeView().preferredColorScheme(.dark) } }
}

struct Icone: View {
    let a: Atalho
    var tamanho: CGFloat = 56
    var rotulo = true
    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: tamanho * 0.23).fill(a.cor.gradient)
                Image(systemName: a.simbolo).font(.system(size: tamanho * 0.45)).foregroundColor(.white)
            }.frame(width: tamanho, height: tamanho)
            if rotulo { Text(a.nome).font(.caption2).foregroundColor(.white).lineLimit(1) }
        }
    }
}

struct HomeView: View {
    @AppStorage("tema") var tema = "azul"
    @AppStorage("notas") var notas = ""
    @AppStorage("favs") var favsRaw = "WhatsApp,Instagram,YouTube,Spotify"
    @State var gaveta = false
    @State var painel = false
    @State var escolherTema = false
    @State var bateria = ""

    var cores: [Color] { temas.first { $0.0 == tema }?.1 ?? temas[0].1 }
    var favs: [Atalho] { favsRaw.split(separator: ",").compactMap { n in catalogo.first { $0.nome == String(n) } } }
    var dock: [Atalho] { ["Telefone", "Mensagens", "Safari", "Música"].compactMap { n in catalogo.first { $0.nome == n } } }

    var body: some View {
        ZStack {
            LinearGradient(colors: cores, startPoint: .top, endPoint: .bottom).ignoresSafeArea()
                .onLongPressGesture { escolherTema = true }
            VStack(spacing: 14) {
                TimelineView(.periodic(from: .now, by: 1)) { ctx in
                    VStack(spacing: 2) {
                        Text(ctx.date, format: .dateTime.hour().minute())
                            .font(.system(size: 72, weight: .thin)).foregroundColor(.white)
                        Text(ctx.date, format: .dateTime.weekday(.wide).day().month(.wide))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                Text(bateria).font(.footnote).foregroundColor(.white.opacity(0.6))
                TextField("Notas rápidas...", text: $notas, axis: .vertical)
                    .lineLimit(3...4).padding(14).foregroundColor(.white)
                    .background(Color.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 18))
                if favs.isEmpty {
                    Text("Abra a gaveta e segure um app para fixá-lo aqui")
                        .font(.caption).foregroundColor(.white.opacity(0.5))
                } else {
                    HStack {
                        ForEach(favs) { a in
                            Icone(a: a, tamanho: 50).frame(maxWidth: .infinity).onTapGesture { abrir(a.url) }
                        }
                    }
                }
                Spacer()
                Text("Cima: apps  |  Baixo: controles  |  Segure: tema")
                    .font(.caption2).foregroundColor(.white.opacity(0.5))
                HStack(spacing: 22) {
                    ForEach(dock) { a in Icone(a: a, rotulo: false).onTapGesture { abrir(a.url) } }
                }
                .padding(10).background(Color.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 30))
            }
            .padding(.horizontal, 24).padding(.top, 30)
        }
        .environment(\.locale, Locale(identifier: "pt_BR"))
        .simultaneousGesture(DragGesture(minimumDistance: 40).onEnded { v in
            if v.translation.height < -80 { gaveta = true }
            else if v.translation.height > 80 { painel = true }
        })
        .sheet(isPresented: $gaveta) { Gaveta(favsRaw: $favsRaw).presentationDetents([.large]) }
        .sheet(isPresented: $painel) {
            Painel(onTema: {
                painel = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { escolherTema = true }
            }).presentationDetents([.medium])
        }
        .confirmationDialog("Tema", isPresented: $escolherTema) {
            ForEach(temas, id: \.0) { t in Button(t.0) { tema = t.0 } }
        }
        .onAppear {
            UIDevice.current.isBatteryMonitoringEnabled = true
            let l = UIDevice.current.batteryLevel
            bateria = l < 0 ? "" : "Bateria \(Int(l * 100))%"
        }
    }
}

struct Gaveta: View {
    @Binding var favsRaw: String
    @State var busca = ""
    var lista: [Atalho] { busca.isEmpty ? catalogo : catalogo.filter { $0.nome.localizedCaseInsensitiveContains(busca) } }

    func fixado(_ a: Atalho) -> Bool { favsRaw.split(separator: ",").contains { String($0) == a.nome } }
    func alternar(_ a: Atalho) {
        var l = favsRaw.split(separator: ",").map(String.init)
        if let i = l.firstIndex(of: a.nome) { l.remove(at: i) } else if l.count < 4 { l.append(a.nome) }
        favsRaw = l.joined(separator: ",")
    }

    var body: some View {
        ZStack {
            Color(hex: 0x101828).ignoresSafeArea()
            VStack {
                TextField("Pesquisar apps", text: $busca)
                    .padding(12).foregroundColor(.white).background(Color.white.opacity(0.14), in: Capsule())
                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 18) {
                        ForEach(lista) { a in
                            Icone(a: a).onTapGesture { abrir(a.url) }
                                .contextMenu {
                                    Button(fixado(a) ? "Remover dos favoritos" : "Fixar na tela inicial") { alternar(a) }
                                }
                        }
                    }.padding(.top, 12)
                }
            }.padding()
        }
    }
}

struct Painel: View {
    var onTema: () -> Void
    let tiles: [(String, String)] = [
        ("Wi-Fi", "App-Prefs:WIFI"), ("Bluetooth", "App-Prefs:Bluetooth"),
        ("Rede móvel", "App-Prefs:MOBILE_DATA_SETTINGS_ID"), ("Som", "App-Prefs:Sounds"),
        ("Tela", "App-Prefs:DISPLAY"), ("Ajustes", UIApplication.openSettingsURLString)
    ]
    func tile(_ nome: String, _ acao: @escaping () -> Void) -> some View {
        Button(action: acao) {
            Text(nome).foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 22)
                .background(Color.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 18))
        }
    }
    var body: some View {
        ZStack {
            Color(hex: 0x101828).ignoresSafeArea()
            VStack(spacing: 12) {
                Text("Controles rápidos").font(.headline).foregroundColor(.white)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 12) {
                    ForEach(tiles, id: \.0) { t in tile(t.0) { abrir(t.1) } }
                }
                tile("Trocar tema") { onTema() }
            }.padding()
        }
    }
}
