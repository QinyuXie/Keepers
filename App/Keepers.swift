import SwiftUI
import KeepersCore

enum MomentRoute {
    case today, lunch, tokyo

    var coverAsset: String {
        switch self {
        case .today: "gym"
        case .lunch: "lunch"
        case .tokyo: "tokyo"
        }
    }
}

// 仅适用于示例数据：照片 ID 的场景前缀对应同名的 Assets 图片。
private func sampleAsset(for id: PhotoID) -> String {
    String(id.rawValue.prefix { $0 != "-" })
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

@main struct KeepersApp: App {
    private let referenceDate: Date
    private let calendar: Calendar
    private let momentSource: any MomentSource

    init() {
        let arguments = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)
        let date = (arguments["referenceDate"] as? String).flatMap { try? Date.ISO8601FormatStyle().parse($0) } ?? Date()
        var calendar = Calendar.current
        if let identifier = arguments["timeZone"] as? String, let zone = TimeZone(identifier: identifier) {
            calendar.timeZone = zone
        }
        self.referenceDate = date
        self.calendar = calendar
        self.momentSource = SampleMomentSource(referenceDate: date, calendar: calendar)
    }

    var body: some Scene {
        WindowGroup {
            Flow(momentSource: momentSource, referenceDate: referenceDate, calendar: calendar)
                .preferredColorScheme(.dark).tint(.blue)
        }
    }
}

enum Page: Hashable { case picking(Moment), result(Moment) }
struct Flow: View {
    @State private var path: [Page] = []
    @State private var group = 0
    @State private var current = 2
    @State private var selected: Set<Int> = [2, 10]
    @State private var expanded = true
    @State private var choice = 0
    @State private var album = "归档"
    @State private var notice: String?
    @State private var remainingSheet = false
    @State private var search = ""
    private let momentSource: any MomentSource
    private let referenceDate: Date
    private let calendar: Calendar
    @State private var recentMoments: [Moment] = []

    init(momentSource: any MomentSource, referenceDate: Date, calendar: Calendar) {
        self.momentSource = momentSource
        self.referenceDate = referenceDate
        self.calendar = calendar
    }
    var body: some View {
        NavigationStack(path: $path) {
            home.navigationDestination(for: Page.self) { page in
                switch page { case .picking(let item): picking(item)
                case .result(let item): result(item) }
            }
        }
        .task {
            guard recentMoments.isEmpty, let loaded = try? await momentSource.recentMoments() else { return }
            recentMoments = loaded
            let args = ProcessInfo.processInfo.arguments
            if args.contains("-picking") || args.contains("-result"),
               let item = loaded.first(where: { $0.id.rawValue == "workout-sunset" }) {
                open(item, showResult: args.contains("-result"))
            }
        }
        .alert("演示模式", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) {
            Button("好") { notice = nil }
        } message: { Text(notice ?? "") }

    }
    func open(_ item: Moment, showResult: Bool = false) {
        group = item.id.rawValue == "tokyo" ? min(12, item.groupCount - 1) : 0
        var offset = 0
        var picks = Set<Int>()
        for photoGroup in item.groups {
            picks.insert(offset + min(2, photoGroup.photos.count - 1))
            offset += photoGroup.photos.count
        }
        selected = picks
        current = min(2, item.groups[group].photos.count - 1)
        choice = 0
        album = "归档"
        expanded = true
        path = showResult ? [.picking(item), .result(item)] : [.picking(item)]
    }
    @ViewBuilder
    func card(route: MomentRoute, id: String, featured: Bool = false) -> some View {
        if let item = recentMoments.first(where: { $0.id.rawValue == id }) {
            momentCard(item, route: route, featured: featured)
                .accessibilityIdentifier("moment-" + id)
        }
    }

    func momentCard(_ item: Moment, route: MomentRoute, featured: Bool) -> some View {
        let pending = item.groups.filter { $0.photos.count > 1 }.count
        let pickedGroups = 12 // 东京的已挑组数是临时值，等待挑片进度模型。
        return Button { open(item) } label: {
            ZStack(alignment: .bottomLeading) {
                GeometryReader { box in
                    HStack(spacing: 2) {
                        Shot(asset: route.coverAsset)
                        if featured { Shot(asset: "sunset").frame(width: box.size.width * 0.38) }
                    }
                }
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(dateLabel(for: item, referenceDate: referenceDate, calendar: calendar)).font(.footnote)
                        Text(item.title).font(featured ? .title2.bold() : .headline)
                        if route == .tokyo {
                            Text("\(item.photoCount) 张").font(.footnote)
                            ProgressView(value: Double(pickedGroups), total: Double(item.groupCount)).tint(.white)
                        }
                        Text(route == .tokyo ? "已挑 \(pickedGroups) / \(item.groupCount) 组" : "\(item.photoCount) 张 · \(pending) 组待挑").font(.footnote)
                    }
                    if featured {
                        Spacer()
                        Text("开始挑").font(.headline).padding(.horizontal, 14).frame(minHeight: 44).background { Capsule().fill(.blue).brightness(-0.22) }
                    }
                }.padding(featured ? 16 : 10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background {
                        // Keep the entire caption on the dark portion, including at larger text sizes.
                        Color.black.opacity(0.86)
                            .overlay(alignment: .top) {
                                LinearGradient(colors: [.clear, .black.opacity(0.86)], startPoint: .top, endPoint: .bottom)
                                    .frame(height: 24).offset(y: -24)
                            }
                    }
            }.foregroundStyle(.white).aspectRatio(featured ? 1.48 : 1.24, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: featured ? 26 : 18))
        }.buttonStyle(.plain)
    }
    var home: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                card(route: .today, id: "workout-sunset", featured: true)
                HStack {
                    card(route: .lunch, id: "lunch")
                    card(route: .tokyo, id: "tokyo")
                }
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
                Button { notice = "示例照片预计可释放约 14.6 GB。" } label: {
                    HStack {
                        Label("可释放约 14.6 GB", systemImage: "internaldrive")
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(.secondary)
                    }.frame(minHeight: 44).contentShape(Rectangle())
                }.buttonStyle(.plain)
            }.padding(.horizontal)
        }.navigationTitle("最近")
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $search, prompt: "搜索照片里的文字")
        .onSubmit(of: .search) { notice = "示例照片没有已识别的文字。" }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("设置", systemImage: "gearshape") { notice = "第一阶段使用本地示例照片。" }
            }
            DefaultToolbarItem(kind: .search, placement: .bottomBar)
        }
    }
    func assessment(_ index: Int, asset: String) -> String {
        switch index {
        case 2: return "AI 推荐"
        case 1: return "轻微模糊"
        case 3: return asset == "gym" ? "闭眼" : "水平歪斜"
        default: return ["构图偏紧", "曝光不足", "主体偏离中心"][index % 3]
        }
    }
    func recommendation(for asset: String) -> String {
        switch asset {
        case "gym": "表情自然，最清晰"
        case "sunset": "远岸清晰，水平端正"
        default: "细节清晰，构图完整"
        }
    }
    func picking(_ item: Moment) -> some View {
        let photos = item.groups[group].photos
        let offset = item.groups.prefix(group).reduce(0) { $0 + $1.photos.count }
        let activeID = offset + current
        let lastGroup = group == item.groupCount - 1
        let scene = sampleAsset(for: photos[0].id)
        let title = scene == "gym" ? "健身后" : scene == "sunset" ? "日落" : item.title
        return ViewThatFits(in: .vertical) {
            pickingContent(photos: photos, offset: offset)
            ScrollView { pickingContent(photos: photos, offset: offset) }
        }.navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .principal) {
            VStack {
                Text(title).font(.headline)
                Text("第 \(group+1) / \(item.groupCount) 组 · 共 \(photos.count) 张").font(.footnote)
            }
        } }
        .safeAreaInset(edge: .bottom) {
            HStack {
                Button { if !selected.insert(activeID).inserted { selected.remove(activeID) } } label: {
                    Label(selected.contains(activeID) ? "已选中" : "选中", systemImage: selected.contains(activeID) ? "checkmark.circle" : "circle").frame(maxWidth: .infinity,minHeight: 44)
                }.buttonStyle(.glass)
                Button {
                    if lastGroup { path.append(.result(item)) }
                    else {
                        group += 1
                        current = min(2, item.groups[group].photos.count - 1)
                        expanded = true
                    }
                } label: { Text(lastGroup ? "查看结果 ›" : "下一组 ›").frame(maxWidth: .infinity,minHeight: 44) }.buttonStyle(.glassProminent)
            }.padding(.horizontal)
        }
    }
    func pickingContent(photos: [Photo], offset: Int) -> some View {
        let asset = sampleAsset(for: photos[current].id)
        return VStack(alignment: .leading, spacing: 10) {
            Color.clear.frame(minHeight: 100, idealHeight: 100, maxHeight: .infinity)
                .overlay {
                    Image(assetName(asset, current)).resizable().scaledToFit()
                        .blur(radius: current == 1 ? 2 : 0)
                }
            Label(current == 2 ? "AI 推荐 · " + recommendation(for: asset) : assessment(current, asset: asset), systemImage: current == 2 ? "sparkles" : "exclamationmark.circle").font(.footnote)
            DisclosureGroup(isExpanded: $expanded) {
                HStack(alignment: .top) {
                    ForEach(photos.indices.dropFirst().prefix(3), id: \.self) { i in
                        Button { current = i } label: {
                            VStack {
                                Color.clear.aspectRatio(1.15, contentMode: .fit)
                                    .overlay {
                                        GeometryReader { box in
                                            Image(assetName(sampleAsset(for: photos[i].id), i)).resizable().scaledToFill()
                                                .frame(width: box.size.width, height: box.size.height, alignment: .top)
                                                .scaleEffect(asset == "gym" ? 2.15 : 1.55, anchor: asset == "gym" ? UnitPoint(x: 0.48, y: 0.06) : .center)
                                                .blur(radius: i == 1 ? 1 : 0)
                                        }
                                    }.clipShape(.rect(cornerRadius: 8))
                                Text(assessment(i, asset: sampleAsset(for: photos[i].id))).font(.caption)
                            }
                        }.buttonStyle(.plain)
                    }
                }
            } label: { Text(asset == "gym" ? "脸部对比" : "细节对比").font(.headline).frame(minHeight: 44) }
            ScrollView(.horizontal) {
                HStack {
                    ForEach(photos.indices, id: \.self) { i in
                        Button { current = i } label: {
                            Shot(asset: sampleAsset(for: photos[i].id), index: i).frame(width: 48, height: 48).clipShape(.rect(cornerRadius: 7))
                                .overlay(alignment: .topLeading) { if i == 2 { Image(systemName: "sparkles").background(.black.opacity(0.6)) } }
                                .overlay(alignment: .bottomTrailing) { if selected.contains(offset + i) { Image(systemName: "checkmark.circle.fill").symbolRenderingMode(.palette).foregroundStyle(.white,.blue) } }
                                .overlay { RoundedRectangle(cornerRadius: 7).strokeBorder(current == i ? Color.blue : .clear, lineWidth: 2) }
                        }.buttonStyle(.plain).accessibilityLabel("照片 \(i+1)")
                    }
                }
            }.fixedSize(horizontal: false, vertical: true).id(group)
            Text("本组已选 \(photos.indices.filter { selected.contains(offset + $0) }.count) 张").font(.footnote).frame(maxWidth: .infinity)
        }.padding(.horizontal)
    }
    private struct ResultPhoto: Identifiable {
        let id: Int // Same flattened position used by the selection set.
        let photo: Photo
        let indexInGroup: Int

        var thumbnail: Shot { Shot(asset: sampleAsset(for: photo.id), index: indexInGroup) }
        var shareImage: Image { Image(assetName(sampleAsset(for: photo.id), indexInGroup)) }
    }

    func result(_ item: Moment) -> some View {
        var picked: [ResultPhoto] = []
        var remaining: [ResultPhoto] = []
        var groupOffset = 0
        for group in item.groups {
            for (index, photo) in group.photos.enumerated() {
                let entry = ResultPhoto(id: groupOffset + index, photo: photo, indexInGroup: index)
                if selected.contains(entry.id) {
                    picked.append(entry)
                } else {
                    remaining.append(entry)
                }
            }
            groupOffset += group.photos.count
        }
        return List {
            VStack(alignment: .leading) {
                Text("已挑出 \(picked.count) 张").font(.largeTitle.bold())
                Text("\(dateLabel(for: item, referenceDate: referenceDate, calendar: calendar)) · \(item.title)").foregroundStyle(.secondary)
            }.listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16)).listRowSeparator(.hidden)
            ScrollView(.horizontal) {
                LazyHStack(spacing: 4) {
                    ForEach(picked) { entry in
                        entry.thumbnail.containerRelativeFrame(.horizontal, count: 2, spacing: 4).clipShape(.rect(cornerRadius: 14))
                    }
                }
            }.frame(height: 205).listRowSeparator(.hidden)
            HStack {
                ShareLink(items: picked.map(\.shareImage), preview: { SharePreview("挑出的照片", image: $0) }) {
                    Label("分享", systemImage: "square.and.arrow.up").frame(maxWidth: .infinity,minHeight: 44)
                }.buttonStyle(.glass)
                Button { notice = "已模拟存入相簿。" } label: {
                    Label("存入相簿", systemImage: "rectangle.stack").frame(maxWidth: .infinity,minHeight: 44)
                }.buttonStyle(.glass)
            }.disabled(picked.isEmpty).listRowSeparator(.hidden)
            HStack {
                Text("剩下的 \(remaining.count) 张").font(.title2.bold())
                Spacer()
                Button("查看 ›") { remainingSheet = true }.frame(minHeight: 44)
            }.listRowSeparator(.hidden)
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
                        Menu {
                            ForEach(["归档","稍后整理","备选"], id: \.self) { name in Button(name) { album = name; choice = 1 } }
                        } label: {
                            HStack { Text(album); Image(systemName: "chevron.down").font(.footnote) }.frame(minHeight: 44)
                        }
                    }
                    if choice == i { Image(systemName: "checkmark").foregroundStyle(.blue) }
                }.listRowInsets(EdgeInsets(top: 2, leading: 16, bottom: 2, trailing: 16))
                    .listRowSeparator(.hidden, edges: .top)
                    .listRowSeparator(i < 2 ? .visible : .hidden, edges: .bottom)
            }
        }.listStyle(.plain).navigationBarTitleDisplayMode(.inline)
            .safeAreaInset(edge: .bottom) {
                Button { path.removeAll() } label: { Text("完成").frame(maxWidth: .infinity,minHeight: 44) }.buttonStyle(.glassProminent).padding(.horizontal)
            }
            .sheet(isPresented: $remainingSheet) {
                NavigationStack {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 92))]) {
                            ForEach(remaining) { entry in
                                entry.thumbnail.aspectRatio(1, contentMode: .fit).accessibilityLabel("照片 \(entry.id + 1)")
                            }
                        }.padding()
                    }.navigationTitle("剩下的 \(remaining.count) 张")
                        .toolbar { Button("完成") { remainingSheet = false } }
                }
            }
    }
}
