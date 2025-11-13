//  profile.swift
//  Try
//
//  Created by Sara alkhouzaie on 15/05/1447 AH.
//

import SwiftUI

struct WelcomePage: View {
    @StateObject private var userManager = UserManager.shared
    @State private var showNameEdit = false
    @State private var showCategories = false
    @State private var tempName = ""
    @State private var selectedCategories: [String] = []

    let categories = [
        "رياضية",
        "الفنية والإبداعية",
        "الاجتماعية",
        "الألعاب الإلكترونية",
        "الثقافية",
        "القراءة",
        "الطهي"
    ]
    
    let purpleColor = Color(hex: "7165E2")
    
    var body: some View {
        ZStack {
            if showNameEdit {
                nameEditView
            } else if showCategories {
                categoriesView
            } else {
                mainView
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
        .toolbar(.hidden, for: .tabBar)
        .onAppear {
            loadUserData()
        }
    }

    // MARK: - Load User Data
    private func loadUserData() {
        tempName = userManager.userName
        selectedCategories = userManager.userFavoriteCategories
    }
    
    // MARK: - Main View
    var mainView: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    // Profile Card
                    VStack(spacing: 0) {
                    // Header with purple background
                    ZStack {
                        purpleColor
                        
                        VStack(spacing: 16) {
                            // Profile Icon
                            ZStack {
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 96, height: 96)
                                    .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
                                
                                Image(systemName: "person.fill")
                                    .font(.system(size: 48))
                                    .foregroundColor(purpleColor)
                            }
                            
                            Text("أهلاً \(userManager.userName)")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .padding(.top, 24)
                        .padding(.bottom, 100)
                    }
                    VStack {
                        HStack {
                            Spacer()
                            Button(action: {}) {
                                Image(systemName: "arrow.forward")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.white)
                            }
                            .padding(.trailing, 16)
                            .padding(.top, 12)
                        }
                        Spacer()
                    }
                
                    
                    // Welcome Message
                    VStack {
                        Text("نحن سعداء بوجودك معنا! استكشف المنصة واستمتع بتجربة فريدة ومميزة")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 20)
                    }
                    .background(Color.white)
                    
                    Divider()
                        .padding(.horizontal, 24)
                    
                    // Options
                    VStack(spacing: 12) {
                        // Change Name Button
                        Button(action: {
                            showNameEdit = true
                        }) {
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(Color(hex: "F0EEFF"))
                                        .frame(width: 44, height: 44)
                                    
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(purpleColor)
                                }
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("تغيير الاسم")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.primary)
                                    
                                    Text("قم بتعديل اسمك الشخصي")
                                        .font(.system(size: 12))
                                        .foregroundColor(.gray)
                                }
                                
                                Spacer()
                                
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray)
                            }
                            .padding(12)
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                        
                        // Change Interests Button
                        Button(action: {
                            showCategories = true
                        }) {
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(Color(hex: "F0EEFF"))
                                        .frame(width: 44, height: 44)
                                    
                                    Image(systemName: "tag.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(purpleColor)
                                }
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("تغيير الاهتمامات")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.primary)
                                    
                                    Text("عدّل اختياراتك المفضلة")
                                        .font(.system(size: 12))
                                        .foregroundColor(.gray)
                                }
                                
                                Spacer()
                                
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray)
                            }
                            .padding(12)
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 20)
                    
                    // Selected Categories
                    VStack(alignment: .leading, spacing: 8) {
                        Text("اهتماماتك الحالية:")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        FlowLayout(alignment: .trailing, spacing: 8) {
                            ForEach(selectedCategories, id: \.self) { category in
                                Text(category)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(purpleColor)
                                    .cornerRadius(20)
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12)
                }
                .background(Color.white)
                .cornerRadius(24)
                .shadow(color: Color.black.opacity(0.1), radius: 12, x: 0, y: 4)
                .padding(.horizontal, 24)
                .padding(.top, 16)
                
                // Save All Button
                Button(action: {
                    // Data is automatically saved through UserManager, this button is optional
                    // Could add haptic feedback or show a success message here
                }) {
                    Text("البيانات محفوظة تلقائياً")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(purpleColor.opacity(0.6))
                        .cornerRadius(16)
                }
                .disabled(true)
                .padding(.horizontal, 24)
                .padding(.top, 16)

                Spacer()
                }
            }
        }
    }

    // MARK: - Name Edit View
    var nameEditView: some View {
        ZStack {
            purpleColor
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                
                VStack(spacing: 24) {
                    // Icon
                    ZStack {
                        Circle()
                            .fill(purpleColor)
                            .frame(width: 80, height: 80)
                        
                        Image(systemName: "person.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                    }
                    
                    // Title
                    VStack(spacing: 8) {
                        Text("تعديل الاسم")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.primary)
                        
                        Text("يمكنك تغيير اسمك هنا")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                    
                    // Text Field
                    TextField("أدخل اسمك", text: $tempName)
                        .font(.system(size: 18))
                        .multilineTextAlignment(.trailing)
                        .padding()
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.purple.opacity(0.3), lineWidth: 2)
                        )
                        .cornerRadius(12)
                    
                    // Buttons
                    HStack(spacing: 12) {
                        Button(action: {
                            showNameEdit = false
                        }) {
                            Text("إلغاء")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.gray.opacity(0.2))
                                .cornerRadius(12)
                        }
                        
                        Button(action: {
                            userManager.userName = tempName
                            showNameEdit = false
                        }) {
                            Text("حفظ")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(purpleColor)
                                .cornerRadius(12)
                        }
                    }
                }
                .padding(32)
                .background(Color.white)
                .cornerRadius(24)
                .padding(.horizontal, 24)
                
                Spacer()
            }
        }
    }
    
    // MARK: - Categories View
    var categoriesView: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 8) {
                Text("اختر اهتماماتك")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.primary)
                
                Text("لاكتشاف أنشطة جديدة ستستمتع بها")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            .padding(.top, 24)
            .padding(.bottom, 24)
            
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(categories, id: \.self) { category in
                        Button(action: {
                            toggleCategory(category)
                        }) {
                            Text(category)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(selectedCategories.contains(category) ? .white : .primary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    selectedCategories.contains(category) ? purpleColor : Color.white
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(purpleColor, lineWidth: selectedCategories.contains(category) ? 0 : 2)
                                )
                                .cornerRadius(12)
                        }
                    }
                }
                .padding(.horizontal, 24)
            }
            
            // Save Button
            Button(action: {
                userManager.userFavoriteCategories = selectedCategories
                showCategories = false
            }) {
                Text("حفظ التغييرات")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(purpleColor)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 24)
        }
        .background(Color.white)
    }
    
    // MARK: - Helper Functions
    func toggleCategory(_ category: String) {
        if let index = selectedCategories.firstIndex(of: category) {
            selectedCategories.remove(at: index)
        } else {
            selectedCategories.append(category)
        }
    }
}

// MARK: - Flow Layout for Tags
struct FlowLayout: Layout {
    var alignment: HorizontalAlignment = .leading
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            alignment: alignment,
            spacing: spacing
        )
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            alignment: alignment,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            let frame = result.frames[index]
            let position = CGPoint(
                x: bounds.minX + frame.minX,
                y: bounds.minY + frame.minY
            )
            subview.place(at: position, proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var size: CGSize
        var frames: [CGRect]
        
        init(in maxWidth: CGFloat, subviews: Subviews, alignment: HorizontalAlignment, spacing: CGFloat) {
            var frames: [CGRect] = []
            var lines: [[CGRect]] = []
            var currentLine: [CGRect] = []
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0
            
            // First pass: group items into lines
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if currentX + size.width > maxWidth && currentX > 0 {
                    lines.append(currentLine)
                    currentLine = []
                    currentY += lineHeight + spacing
                    currentX = 0
                    lineHeight = 0
                }
                
                let frame = CGRect(x: currentX, y: currentY, width: size.width, height: size.height)
                currentLine.append(frame)
                lineHeight = max(lineHeight, size.height)
                currentX += size.width + spacing
            }
            
            if !currentLine.isEmpty {
                lines.append(currentLine)
            }
            
            // Second pass: adjust positions based on alignment
            if alignment == .trailing {
                for line in lines {
                    let lineWidth = line.last!.maxX
                    let offset = maxWidth - lineWidth
                    
                    for frame in line {
                        frames.append(CGRect(x: frame.minX + offset, y: frame.minY, width: frame.width, height: frame.height))
                    }
                }
            } else {
                for line in lines {
                    frames.append(contentsOf: line)
                }
            }
            
            self.frames = frames
            self.size = CGSize(width: maxWidth, height: currentY + lineHeight)
        }
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Preview
struct WelcomePage_Previews: PreviewProvider {
    static var previews: some View {
        WelcomePage()
    }
}
