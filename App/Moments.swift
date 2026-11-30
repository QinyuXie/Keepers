import SwiftUI
import UniformTypeIdentifiers

enum Moment: Int, CaseIterable {
    case today, lunch, tokyo
    var title: String { ["健身后和日落", "午饭", "东京旅行"][rawValue] }
    var date: String { ["今天", "昨天", "11月3日–9日"][rawValue] }
    var counts: [Int] {
        switch self {
        case .today: [8, 28]
        case .lunch: [11]
        case .tokyo: Array(repeating: 24, count: 14) + Array(repeating: 23, count: 22)
        }
    }
    var total: Int { counts.reduce(0,+) }
    var start: Int { self == .tokyo ? 12 : 0 }
    func asset(_ group: Int) -> String {
        switch self {
        case .today: group == 0 ? "gym" : "sunset"
        case .lunch: "lunch"
        case .tokyo: "tokyo"
        }
    }
    func offset(_ group: Int) -> Int { counts.prefix(group).reduce(0,+) }
    func group(for id: Int) -> Int {
        counts.indices.first { id < offset($0 + 1) } ?? 0
    }
}

func assetName(_ scene: String, _ index: Int) -> String {
    if scene == "gym" {
        if index == 1 { return "gymSoft" }
        if index == 3 { return "gymClosed" }
    }
    if scene == "sunset" && index == 3 { return "sunsetTilted" }
    return scene
}

struct Shot: View {
    let asset: String
    var index = 2
    var body: some View {
        GeometryReader { box in
            Image(assetName(asset, index)).resizable().scaledToFill()
                .scaleEffect(1 + CGFloat(index % 5) * 0.018)
                .blur(radius: index == 1 ? 2 : 0)
                .frame(width: box.size.width, height: box.size.height).clipped()
        }
    }
}

@main struct MomentsApp: App {
    var body: some Scene { WindowGroup { Flow().preferredColorScheme(.dark).tint(.blue) } }
}

enum Page: Hashable { case picking, result }
struct Flow: View {
    @State private var moment = Moment.today
    @State private var path: [Page]
    @State private var group = 0
    @State private var current = 2
    @State private var selected: Set<Int> = [2, 10]
    @State private var expanded = true
    @State private var choice = 0
    @State private var album = "归档"
    @State private var notice: String?
    @State private var remainingSheet = false
    @State private var search = ""
    init() {
        let args = ProcessInfo.processInfo.arguments
        _path = State(initialValue: args.contains("-result") ? [.result] : args.contains("-picking") ? [.picking] : [])
    }
    var body: some View {
        NavigationStack(path: $path) {
            home.navigationDestination(for: Page.self) { page in
                switch page { case .picking: picking
                case .result: result }
            }
        }
        .alert("演示模式", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) {
            Button("好") { notice = nil }
        } message: { Text(notice ?? "") }
        .sheet(isPresented: $remainingSheet) {
            NavigationStack {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 92))]) {
                        ForEach(remaining, id: \.self) { id in
                            photo(id).aspectRatio(1, contentMode: .fit).accessibilityLabel("照片 \(id + 1)")
                        }
                    }.padding()
                }.navigationTitle("剩下的 \(remaining.count) 张")
                    .toolbar { Button("完成") { remainingSheet = false } }
            }
        }
    }
    func open(_ item: Moment) {
        moment = item
        group = item.start
        selected = Set(item.counts.indices.map { item.offset($0) + 2 })
        current = 2
        choice = 0
        album = "归档"
        expanded = true
        path = [.picking]
    }
    func card(_ item: Moment, featured: Bool = false) -> some View {
        Button { open(item) } label: {
            ZStack(alignment: .bottomLeading) {
                GeometryReader { box in
                    HStack(spacing: 2) {
                        Shot(asset: item.asset(0))
                        if featured { Shot(asset: "sunset").frame(width: box.size.width * 0.38) }
                    }
                }
                LinearGradient(colors: [.clear,.black.opacity(0.8)], startPoint: .center, endPoint: .bottom)
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(item.date).font(.footnote)
                        Text(item.title).font(featured ? .title2.bold() : .headline)
                        if item == .tokyo {
                            Text("842 张").font(.footnote)
                            ProgressView(value: 12, total: 36).tint(.white)
                        }
                        Text(item == .tokyo ? "已挑 12 / 36 组" : "\(item.total) 张 · \(item.counts.count) 组待挑").font(.footnote)
                    }
                    if featured {
                        Spacer()
                        Text("开始挑").font(.headline).padding(.horizontal, 14).frame(minHeight: 44).background(.blue, in: Capsule())
                    }
                }.padding(featured ? 16 : 10)
            }.foregroundStyle(.white).aspectRatio(featured ? 1.32 : 1.08, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: featured ? 26 : 18))
        }.buttonStyle(.plain)
    }
    var home: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                card(.today, featured: true)
                HStack { card(.lunch); card(.tokyo) }
                Text("其他照片").font(.title2.bold()).padding(.top, 6)
                HStack {
                    ForEach(0..<4) { i in
                        VStack(spacing: 5) {
                            Image(systemName: ["receipt","doc","iphone","clock"][i]).font(.title2)
                            Text(["票据","文件","截图","临时"][i]).font(.headline)
                            Text(["59","23","312","9"][i]).font(.footnote).foregroundStyle(.secondary)
                        }.frame(maxWidth: .infinity)
                        if i < 3 { Divider() }
                    }
                }
                Divider()
                Label("可释放约 14.6 GB", systemImage: "internaldrive")
            }.padding(.horizontal)
        }.navigationTitle("最近").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Text("最近").font(.largeTitle.bold()) }.sharedBackgroundVisibility(.hidden) }
            .toolbar { ToolbarItem(placement: .topBarTrailing) {
                Button("设置", systemImage: "gearshape") { notice = "第一阶段使用本地示例照片。" }
            } }
            .safeAreaInset(edge: .bottom) {
                HStack {
                    Image(systemName: "magnifyingglass")
                    TextField("搜索照片里的文字", text: $search)
                        .onSubmit { notice = "示例照片没有已识别的文字。" }
                }.padding(.horizontal).frame(minHeight: 48).glassEffect().padding(.horizontal)
            }
    }
    var asset: String { moment.asset(group) }
    var activeID: Int { moment.offset(group) + current }
    var picking: some View {
        GeometryReader { box in
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Image(assetName(asset, current)).resizable().scaledToFit().blur(radius: current == 1 ? 2 : 0)
                        .frame(maxWidth: .infinity).frame(height: box.size.height * 0.43)
                    Label("AI 推荐 03 · " + (asset == "gym" ? "表情自然，最清晰" : asset == "sunset" ? "远岸清晰，水平端正" : "细节清晰，构图完整"), systemImage: "sparkles").font(.footnote)
                    DisclosureGroup(isExpanded: $expanded) {
                        HStack(alignment: .top) {
                            ForEach(1...3, id: \.self) { i in
                                Button { current = i } label: {
                                    VStack {
                                        Color.clear.aspectRatio(1.15, contentMode: .fit)
                                            .overlay {
                                                GeometryReader { box in
                                                    Image(assetName(asset, i)).resizable().scaledToFill()
                                                        .frame(width: box.size.width, height: box.size.height, alignment: .top)
                                                        .scaleEffect(asset == "gym" ? 2.15 : 1.55, anchor: asset == "gym" ? UnitPoint(x: 0.48, y: 0.06) : .center)
                                                        .blur(radius: i == 1 ? 1 : 0)
                                                }
                                            }.clipShape(.rect(cornerRadius: 8))
                                        Text(["02 · 轻微模糊","03 · AI 推荐",asset == "gym" ? "04 · 闭眼" : "04 · 水平歪斜"][i-1]).font(.caption)
                                    }
                                }.buttonStyle(.plain)
                            }
                        }
                    } label: { Text(asset == "gym" ? "脸部对比" : "细节对比").font(.headline).frame(minHeight: 44) }
                    ScrollView(.horizontal) {
                        HStack {
                            ForEach(0..<moment.counts[group], id: \.self) { i in
                                Button { current = i } label: {
                                    Shot(asset: asset, index: i).frame(width: 48, height: 48).clipShape(.rect(cornerRadius: 7))
                                        .overlay(alignment: .topLeading) { if i == 2 { Image(systemName: "sparkles").background(.black.opacity(0.6)) } }
                                        .overlay(alignment: .bottomTrailing) { if selected.contains(moment.offset(group) + i) { Image(systemName: "checkmark.circle.fill").symbolRenderingMode(.palette).foregroundStyle(.white,.blue) } }
                                        .overlay { RoundedRectangle(cornerRadius: 7).strokeBorder(current == i ? Color.blue : .clear, lineWidth: 2) }
                                }.buttonStyle(.plain).accessibilityLabel("照片 \(i+1)")
                            }
                        }
                    }.id(group)
                    Text("本组已选 \((0..<moment.counts[group]).filter { selected.contains(moment.offset(group) + $0) }.count) 张").font(.footnote).frame(maxWidth: .infinity)
                }.padding(.horizontal)
            }
        }.navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .principal) {
            VStack {
                Text(moment == .today ? (group == 0 ? "健身后" : "日落") : moment.title).font(.headline)
                Text("第 \(group+1) / \(moment.counts.count) 组 · 共 \(moment.counts[group]) 张").font(.footnote)
            }
        } }
        .safeAreaInset(edge: .bottom) {
            HStack {
                Button { if !selected.insert(activeID).inserted { selected.remove(activeID) } } label: {
                    Label(selected.contains(activeID) ? "已选中" : "选中", systemImage: selected.contains(activeID) ? "checkmark.circle" : "circle").frame(maxWidth: .infinity,minHeight: 44)
                }.buttonStyle(.glass)
                Button {
                    if group + 1 == moment.counts.count { path.append(.result) }
                    else { group += 1; current = 2; expanded = true }
                } label: { Text(group + 1 == moment.counts.count ? "查看结果 ›" : "下一组 ›").frame(maxWidth: .infinity,minHeight: 44) }.buttonStyle(.glassProminent)
            }.padding(.horizontal)
        }
    }
    func photo(_ id: Int) -> Shot {
        let g = moment.group(for: id)
        return Shot(asset: moment.asset(g), index: id - moment.offset(g))
    }
    var remaining: [Int] { (0..<moment.total).filter { !selected.contains($0) } }
    var result: some View {
        List {
            VStack(alignment: .leading) {
                Text("已挑出 \(selected.count) 张").font(.largeTitle.bold())
                Text("\(moment.date) · \(moment.title)").foregroundStyle(.secondary)
            }
            ScrollView(.horizontal) {
                LazyHStack(spacing: 4) {
                    ForEach(selected.sorted(), id: \.self) { id in
                        photo(id).containerRelativeFrame(.horizontal, count: 2, spacing: 4).clipShape(.rect(cornerRadius: 14))
                    }
                }
            }.frame(height: 220)
            HStack {
                ShareLink(items: selected.sorted().map { Image(assetName(photo($0).asset, photo($0).index)) }, preview: { SharePreview("挑出的照片", image: $0) }) {
                    Label("分享", systemImage: "square.and.arrow.up").frame(maxWidth: .infinity,minHeight: 44)
                }.buttonStyle(.glass)
                Button { notice = "已模拟存入相簿。" } label: {
                    Label("存入相簿", systemImage: "rectangle.stack").frame(maxWidth: .infinity,minHeight: 44)
                }.buttonStyle(.glass)
            }.disabled(selected.isEmpty)
            HStack {
                Text("剩下的 \(remaining.count) 张").font(.title2.bold())
                Spacer()
                Button("查看 ›") { remainingSheet = true }.frame(minHeight: 44)
            }
            ForEach(0..<3) { i in
                HStack {
                    Button { choice = i } label: {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(["先不处理","放进相簿","删除"][i])
                                if i == 2 { Text("移入系统「最近删除」").font(.footnote).foregroundStyle(.secondary) }
                            }
                            Spacer()
                        }.frame(minHeight: 44).contentShape(Rectangle())
                    }.buttonStyle(.plain)
                    if i == 1 {
                        Menu(album + " ﹀") {
                            ForEach(["归档","稍后整理","备选"], id: \.self) { name in Button(name) { album = name; choice = 1 } }
                        }.frame(minHeight: 44)
                    }
                    if choice == i { Image(systemName: "checkmark").foregroundStyle(.blue) }
                }
            }
        }.listStyle(.plain).navigationBarBackButtonHidden().navigationBarTitleDisplayMode(.inline)
            .safeAreaInset(edge: .bottom) {
                Button { path.removeAll() } label: { Text("完成").frame(maxWidth: .infinity,minHeight: 44) }.buttonStyle(.glassProminent).padding(.horizontal)
            }
    }
}
