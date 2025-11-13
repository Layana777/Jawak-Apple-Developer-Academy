import SwiftUI
import Combine

// MARK: - Models
struct Message: Identifiable, Equatable {
    let id = UUID()
    let content: String
    let isUser: Bool
    let timestamp: Date
}

struct OpenAIResponse: Codable {
    let choices: [Choice]
    
    struct Choice: Codable {
        let message: MessageContent
    }
    
    struct MessageContent: Codable {
        let content: String
    }
}

// MARK: - Activity Data
let activities = """
{
  "رياضية": ["كرة القدم", "السباحة", "الجري في الحديقة", "ركوب الدراجات", "تمارين اليوغا", "كرة السلة", "المشي الجماعي"],
  "الفنية_والإبداعية": ["الرسم بالألوان المائية", "التصوير الفوتوغرافي", "صناعة الحرف اليدوية", "تصميم الجرافيك", "العزف على آلة موسيقية", "الخط العربي", "النحت بالطين"],
  "الاجتماعية": ["تنظيم لقاءات الأصدقاء", "المشاركة في العمل التطوعي", "حضور المناسبات الثقافية", "زيارات عائلية", "تنظيم نقاشات جماعية", "الانضمام إلى نادي اجتماعي"],
  "الالعاب_الكترونية": ["فيفا أو بيس", "ماينكرافت", "ببجي أو فورتنايت", "ألعاب الألغاز الذهنية", "سباقات السيارات", "لعبة الشطرنج الإلكترونية"],
  "الثقافية": ["حضور محاضرات عامة", "زيارة المتاحف", "مشاهدة أفلام وثائقية", "المشاركة في مسابقات ثقافية", "تعلم لغة جديدة", "الاطلاع على تاريخ المدن"],
  "قراءة": ["قراءة روايات عربية", "قراءة كتب تطوير الذات", "قراءة مقالات علمية", "قراءة كتب تاريخية", "قراءة الصحف اليومية", "قراءة الشعر العربي"],
  "الطهي": ["تجربة وصفات جديدة", "إعداد الحلويات", "تعلم الطبخ الصحي", "الطهي الجماعي مع الأصدقاء", "تزيين الأطباق", "تعلم الأكلات العالمية"]
}
"""

// MARK: - View Model
@MainActor
class ChatViewModel: ObservableObject {
    @Published var messages: [Message] = []
    @Published var inputText = ""
    @Published var isLoading = false
    
    private let apiKey = Config.openAIKey  // ⚠️ يجب استبدالها بمفتاحك
    private let apiURL = "YOUR_API_KEY_HERE"
    
    private var systemPrompt: String {
        let userInterests = UserManager.shared.userInterestsForAI
        let userName = UserManager.shared.userName

        return """
        أنت مساعد ذكي متخصص في مساعدة المستخدمين على اختيار النشاط المناسب بناءً على احتياجاتهم.

        معلومات المستخدم:
        - الاسم: \(userName)
        - الاهتمامات المفضلة: \(userInterests)

        الأنشطة المتاحة:
        \(activities)

        مهمتك:
        1. استخدم اسم المستخدم في الترحيب والمحادثة لجعلها أكثر شخصية
        2. ركز على اهتماماته المفضلة (\(userInterests)) عند اقتراح الأنشطة
        3. اسأل المستخدم عن الوقت المتاح لديه
        4. اسأل عن الميزانية/التكلفة المتوقعة
        5. اسأل عن عدد الأشخاص المشاركين (فردي/جماعي)
        6. بناءً على إجاباته واهتماماته المحفوظة، اقترح أفضل 2-3 أنشطة من القائمة المتاحة مع شرح سبب الاختيار

        كن ودوداً ومحادثاً بشكل طبيعي. اطرح سؤالاً واحداً في كل مرة ولا تطرح جميع الأسئلة دفعة واحدة.
        عند اقتراح الأنشطة، أعط الأولوية للأنشطة المرتبطة باهتمامات المستخدم المحفوظة.
        """
    }
    
    init() {
        // رسالة ترحيبية شخصية
        let userName = UserManager.shared.userName
        let welcomeMessage = userName.isEmpty
            ? "مرحباً! 👋 أنا هنا لمساعدتك في اختيار النشاط المناسب. دعني أسألك بعض الأسئلة لأقترح عليك أفضل الخيارات.\n\nكم من الوقت متاح لديك للنشاط؟"
            : "مرحباً \(userName)! 👋 أنا هنا لمساعدتك في اختيار النشاط المناسب بناءً على اهتماماتك. دعني أسألك بعض الأسئلة لأقترح عليك أفضل الخيارات.\n\nكم من الوقت متاح لديك للنشاط؟"

        messages.append(Message(
            content: welcomeMessage,
            isUser: false,
            timestamp: Date()
        ))
    }
    
    func sendMessage() async {
        let userMessage = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !userMessage.isEmpty else { return }
        
        // إضافة رسالة المستخدم
        messages.append(Message(content: userMessage, isUser: true, timestamp: Date()))
        inputText = ""
        isLoading = true
        
        // إعداد طلب API
        var request = URLRequest(url: URL(string: apiURL)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        // بناء تاريخ المحادثة
        var conversationHistory: [[String: String]] = [
            ["role": "system", "content": systemPrompt]
        ]
        
        for msg in messages {
            conversationHistory.append([
                "role": msg.isUser ? "user" : "assistant",
                "content": msg.content
            ])
        }
        
        let body: [String: Any] = [
            "model": "gpt-4",
            "messages": conversationHistory,
            "temperature": 0.7,
            "max_tokens": 500
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            // Check HTTP status
            if let httpResponse = response as? HTTPURLResponse {
                print("Status code: \(httpResponse.statusCode)")
                if httpResponse.statusCode != 200 {
                    print("Response: \(String(data: data, encoding: .utf8) ?? "")")
                }
            }
            
            let decodedResponse = try JSONDecoder().decode(OpenAIResponse.self, from: data)
            
            if let content = decodedResponse.choices.first?.message.content {
                messages.append(Message(content: content, isUser: false, timestamp: Date()))
            }
        } catch {
            messages.append(Message(
                content: "عذراً، حدث خطأ: \(error.localizedDescription)",
                isUser: false,
                timestamp: Date()
            ))
            print("Detailed Error: \(error)")
        }
    }
}

// MARK: - Views
struct ContentView: View {
    @StateObject private var viewModel = ChatViewModel()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Messages List
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                            }
                            
                            if viewModel.isLoading {
                                LoadingIndicator()
                            }
                        }
                        .padding()
                    }
                    .onChange(of: viewModel.messages.count) { _ in
                        if let lastMessage = viewModel.messages.last {
                            withAnimation {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }
                
                Divider()
                
                // Input Bar
                HStack(spacing: 12) {
                    TextField("اكتب رسالتك...", text: $viewModel.inputText, axis: .vertical)
                        .textFieldStyle(.plain)
                        .padding(12)
                        .background(Color(.systemGray6))
                        .cornerRadius(20)
                        .lineLimit(1...5)
                    
                    Button(action: {
                        Task {
                            await viewModel.sendMessage()
                        }
                    }) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(viewModel.inputText.isEmpty ? .gray : .blue)
                    }
                    .disabled(viewModel.inputText.isEmpty || viewModel.isLoading)
                }
                .padding()
            }
            .navigationTitle("مساعد اختيار النشاط")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct MessageBubble: View {
    let message: Message
    
    var body: some View {
        HStack {
            if message.isUser { Spacer() }
            
            VStack(alignment: message.isUser ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .padding(12)
                    .background(message.isUser ? Color.blue : Color(.systemGray5))
                    .foregroundColor(message.isUser ? .white : .primary)
                    .cornerRadius(16)
                    .environment(\.layoutDirection, .rightToLeft)
                
                Text(message.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: 280, alignment: message.isUser ? .trailing : .leading)
            
            if !message.isUser { Spacer() }
        }
    }
}

struct LoadingIndicator: View {
    var body: some View {
        HStack {
            HStack(spacing: 8) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(Color.gray)
                        .frame(width: 8, height: 8)
                        .scaleEffect(index == 1 ? 1.2 : 1.0)
                        .animation(
                            Animation.easeInOut(duration: 0.6)
                                .repeatForever()
                                .delay(Double(index) * 0.2),
                            value: index
                        )
                }
            }
            .padding(12)
            .background(Color(.systemGray5))
            .cornerRadius(16)
            
            Spacer()
        }
    }
}



// MARK: - Chat Assistant View
struct ChatAssistantView: View {
    @StateObject private var viewModel = ChatViewModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background color
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Messages List
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(viewModel.messages) { message in
                                    MessageBubble(message: message)
                                        .id(message.id)
                                }
                                
                                if viewModel.isLoading {
                                    LoadingIndicator()
                                }
                            }
                            .padding()
                        }
                        .onChange(of: viewModel.messages.count) { _ in
                            if let lastMessage = viewModel.messages.last {
                                withAnimation {
                                    proxy.scrollTo(lastMessage.id, anchor: .bottom)
                                }
                            }
                        }
                    }
                    
                    Divider()
                    
                    // Input Bar
                    HStack(spacing: 12) {
                        TextField("اكتب رسالتك...", text: $viewModel.inputText, axis: .vertical)
                            .textFieldStyle(.plain)
                            .padding(12)
                            .background(Color(.systemGray6))
                            .cornerRadius(20)
                            .lineLimit(1...5)
                        
                        Button(action: {
                            Task {
                                await viewModel.sendMessage()
                            }
                        }) {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.system(size: 32))
                                .foregroundColor(viewModel.inputText.isEmpty ? .gray : Color("Purple"))
                        }
                        .disabled(viewModel.inputText.isEmpty || viewModel.isLoading)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                }
            }
            .navigationTitle("مساعد اختيار النشاط")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .tabBar)
        }
        .navigationViewStyle(.stack) // Ensures consistent behavior across devices
    }
}

// MARK: - Preview
#Preview {
    ContentView()
}
