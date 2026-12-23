import SwiftUI
import UIKit

struct LampLoginView: View {
    @EnvironmentObject var store: AppStore
    @State private var lampOn = true
    @State private var lampColor: RGB = Lamp.palette[0]
    @State private var picked = Color.orange
    @State private var username = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var creating = false
    @State private var message = ""
    @State private var remember = false
    @State private var pull: CGFloat = 0
    @FocusState private var focus: Int?

    private let gold = Color(red: 0.79, green: 0.64, blue: 0.16)
    private let dark = Color(red: 0.09, green: 0.10, blue: 0.11)
    private var tint: Color { lampColor.color }

    var body: some View {
        ZStack {
            Color(red: 0.11, green: 0.10, blue: 0.08).ignoresSafeArea()
            ScrollView {
                VStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("MONEYTRACK").font(.system(size: 17, weight: .bold)).foregroundColor(.white)
                        Text("Money Manager").font(.system(size: 12)).foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    lamp
                    dots
                    card
                }
                .padding(18)
            }
        }
        .onAppear {
            lampColor = store.accent
            if let u = UserDefaults.standard.string(forKey: "rememberedUser"), !u.isEmpty {
                username = u
                remember = true
            }
        }
    }

    // MARK: desk lamp (drawn on a 320 x 290 board)
    private func shape(_ pts: [(CGFloat, CGFloat)]) -> Path {
        Path { p in p.addLines(pts.map { CGPoint(x: $0.0, y: $0.1) }) }
    }

    private var lamp: some View {
        ZStack {
            shape([(82, 100), (165, 42), (320, 235), (215, 290)])
                .fill(LinearGradient(colors: [tint.opacity(0.55), tint.opacity(0.04)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .opacity(lampOn ? 1 : 0)
            Circle()
                .fill(RadialGradient(colors: [tint.opacity(0.6), .clear], center: .center, startRadius: 0, endRadius: 90))
                .frame(width: 180, height: 180).position(x: 125, y: 75)
                .opacity(lampOn ? 1 : 0)
            Ellipse().fill(dark).frame(width: 100, height: 20).position(x: 105, y: 275)
            shape([(105, 268), (65, 155), (82, 55)])
                .stroke(Color.black, style: StrokeStyle(lineWidth: 8, lineCap: .round, lineJoin: .round))
            Circle().trim(from: 0.5, to: 1).fill(Color(white: 0.17))
                .frame(width: 112, height: 112)
                .rotationEffect(.degrees(-35)).position(x: 123, y: 71)
            Ellipse()
                .fill(lampOn ? lampColor.mixed(with: RGB(r: 255, g: 255, b: 255), 0.4).color : Color(white: 0.3))
                .frame(width: 116, height: 20)
                .rotationEffect(.degrees(-35)).position(x: 123, y: 71)
            ForEach(Array([CGPoint(x: 88, y: 40), CGPoint(x: 65, y: 155), CGPoint(x: 105, y: 268)].enumerated()), id: \.offset) { item in
                Circle().fill(gold).frame(width: 13, height: 13).position(item.element)
            }
            shape([(95, 90), (93, 140 + pull)]).stroke(Color.gray, lineWidth: 1.5)
            Circle().fill(gold).frame(width: 14, height: 14)
                .frame(width: 44, height: 44).contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { v in pull = min(30, max(0, v.translation.height)) }
                        .onEnded { _ in
                            withAnimation(.spring()) { pull = 0; lampOn.toggle() }
                        }
                )
                .position(x: 93, y: 140 + pull)
            Text(lampOn ? "Pull to turn off" : "Pull to turn on")
                .font(.system(size: 11)).foregroundColor(.white)
                .padding(5).background(Color.black.opacity(0.6))
                .position(x: 170, y: 142)
        }
        .frame(width: 320, height: 290)
    }

    private var dots: some View {
        VStack(spacing: 6) {
            Text("LIGHT COLOUR").font(.system(size: 11)).foregroundColor(.gray)
            HStack(spacing: 12) {
                ForEach(0..<Lamp.palette.count, id: \.self) { i in
                    let c = Lamp.palette[i]
                    let on = c.r == lampColor.r && c.g == lampColor.g && c.b == lampColor.b
                    Circle().fill(c.color).frame(width: 22, height: 22)
                        .padding(3)
                        .overlay(Circle().stroke(Color.white.opacity(on ? 1 : 0), lineWidth: 2))
                        .onTapGesture { lampColor = c; lampOn = true }
                }
                ColorPicker("Custom light colour", selection: $picked, supportsOpacity: false)
                    .labelsHidden()
                    .onChange(of: picked) { c in
                        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
                        UIColor(c).getRed(&r, green: &g, blue: &b, alpha: &a)
                        func byte(_ v: CGFloat) -> Double { (Double(min(1, max(0, v))) * 255).rounded() }
                        lampColor = RGB(r: .init(byte(r)), g: .init(byte(g)), b: .init(byte(b)))
                        lampOn = true
                    }
            }
        }
    }

    // MARK: sign-in card
    private var card: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("MONEYTRACK").font(.system(size: 12, weight: .bold)).foregroundColor(tint)
            Text(creating ? "Create account" : "Welcome").font(.system(size: 32, design: .serif)).foregroundColor(.white)
            Text(creating ? "Choose a username and password." : "Sign in to manage your money.")
                .font(.system(size: 14)).foregroundColor(.gray)

            Text("USERNAME").font(.system(size: 11, weight: .bold)).foregroundColor(.gray)
            box(1) {
                TextField("", text: $username, prompt: Text("Enter username").foregroundColor(.gray))
                    .textInputAutocapitalization(.never).autocorrectionDisabled()
            }
            Text("PASSWORD").font(.system(size: 11, weight: .bold)).foregroundColor(.gray)
            box(2) {
                if showPassword {
                    TextField("", text: $password, prompt: Text("Enter password").foregroundColor(.gray))
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                } else {
                    SecureField("", text: $password, prompt: Text("Enter password").foregroundColor(.gray))
                }
            }

            HStack {
                Button { remember.toggle() } label: {
                    Label("Remember me", systemImage: remember ? "checkmark.square.fill" : "square")
                }
                Spacer()
                Button(showPassword ? "Hide password" : "Show password") { showPassword.toggle() }
            }
            .font(.system(size: 13)).foregroundColor(.gray).tint(tint)

            if !message.isEmpty { Text(message).font(.system(size: 13)).foregroundColor(.red) }

            Button { submit() } label: {
                Text(creating ? "Create account" : "Sign in")
                    .font(.system(size: 16, weight: .bold)).foregroundColor(.black)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(tint, in: RoundedRectangle(cornerRadius: 8))
            }
            .padding(.top, 8)

            Button(creating ? "I already have an account" : "Create a new account") {
                creating.toggle()
                message = ""
            }
            .font(.system(size: 13)).foregroundColor(tint).frame(maxWidth: .infinity)
        }
        .padding(24)
        .background(dark, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(tint.opacity(0.4)))
    }

    private func box<C: View>(_ id: Int, @ViewBuilder _ content: () -> C) -> some View {
        content()
            .focused($focus, equals: id)
            .foregroundColor(.white)
            .padding(.horizontal, 10)
            .frame(height: 40)
            .background(Color.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(focus == id ? tint : Color.white.opacity(0.15)))
    }

    private func submit() {
        message = ""
        if lampOn { store.setAccent(lampColor) }
        let err: String? = creating ? store.createAccount(username, password) : store.signIn(username, password)
        if let e = err {
            message = e
            return
        }
        UserDefaults.standard.set(remember ? username.trimmingCharacters(in: .whitespaces) : "", forKey: "rememberedUser")
        password = ""
    }
}
