import Observation
import SwiftUI

struct RankingScreen: View {
    @Environment(AppModel.self) private var model
    let porkoID: UUID
    @State private var vm = RankingViewModel()
    @State private var missing = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(RankingCopy.title)
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundStyle(PorkoColor.night)
                    .fixedSize(horizontal: false, vertical: true)
                Text(vm.porkoTitle.isEmpty ? "Desde que se armó el Porko." : "\(vm.porkoTitle). Desde que se armó.")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(PorkoColor.inkSoft)

                if missing {
                    Text("No encontramos ese Porko.")
                        .foregroundStyle(PorkoColor.coral)
                } else {
                    ForEach(vm.rows) { row in
                        Text(row.line)
                            .font(.system(.title3, design: .rounded).weight(.bold))
                            .foregroundStyle(row.isPending ? PorkoColor.inkSoft : PorkoColor.night)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(16)
                            .background(row.isFastest ? PorkoColor.yellow.opacity(0.45) : Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                }
            }
            .padding(20)
        }
        .navigationTitle(RankingCopy.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(PorkoColor.cream, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .porkoScreen()
        .task { await load() }
    }

    private func load() async {
        guard let porko = await model.repository.detail(id: porkoID) else {
            missing = true
            return
        }
        vm.load(porko: porko, yourName: model.yourName)
    }
}
