import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = DogViewModel()
    
    @State private var animateDislike = false
    @State private var animateLike = false
    
    @State private var dragOffset: CGSize = .zero
    @State private var rotationAngle: Angle = .zero
    
    private let swipeThreshold: CGFloat = 50
    
    var body: some View {
        VStack {
            Spacer()
            
            Text(viewModel.breedName)
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.black)
                .padding()
                .background(Color.blue.opacity(0.3))
                .cornerRadius(10)
            
            Spacer()
            
            if let dogImageURL = viewModel.dogImageURL {
                AsyncImage(url: dogImageURL) { image in
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: 400)
                        .cornerRadius(20)
                        .shadow(radius: 10)
                        .offset(dragOffset)
                        .rotationEffect(rotationAngle)
                        .onTapGesture {
                            print("--- Image getippt! ---")
                            if let url = viewModel.dogImageURL {
                                print("Aktuelle Bild-Url: \(url.absoluteString)")
                            } else {
                                print("Aktuelle Bild-Url ist nil!")
                            }
                            print("-------------------------------")
                        }
                        .gesture(
                            LongPressGesture(minimumDuration: 1.5)
                                .onEnded { gestureFinished in
                                    if gestureFinished {
                                        print("Langer Druck erkannt -> Like!")
                                        viewModel.likeAction()
                                        animateLike = true
                                    }
                                }
                        )
                        .gesture(
                            DragGesture(minimumDistance: 10, coordinateSpace: .local)
                                .onChanged { value in
                                    dragOffset = value.translation
                                    
                                    let rotationDegrees = Double(value.translation.width / 20.0).clamped(to: -15...15)
                                    rotationAngle = .degrees(rotationDegrees)
                                }
                                .onEnded { value in
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                                        dragOffset = .zero
                                        rotationAngle = .zero
                                }
                                    let horizontalAmount = value.translation.width
                                    let verticalAmount = value.translation.height
                                    
                                    print("Drag beendet: H: \(horizontalAmount), V: \(verticalAmount)")
                                    
                                    if abs(horizontalAmount) > swipeThreshold && abs(verticalAmount) < abs(horizontalAmount) / 1.5 {
                                        
                                        if horizontalAmount > swipeThreshold {
                                            print("Swipe nach rechts erkannt -> Like!")
                                            viewModel.likeAction()
                                            animateLike = true
                                        } else {
                                            print("Swipe nach links erkannt -> Dislike!")
                                            viewModel.dislikeAction()
                                            animateDislike = true
                                        }
                                    }
                                }
                        )
                } placeholder: {
                    ProgressView()
                }
                .frame(width: 300, height: 400)
            } else {
                ProgressView()
            }
            
            Spacer()
            
            HStack {
                Button(action: {
                    viewModel.dislikeAction()
                    animateDislike = true
                    print("Dislike Button getippt! animateDislike: \(animateDislike)")
                }) {
                    Image(systemName: "hand.thumbsdown")
                        .font(.system(size: 50))
                        .symbolEffect(.bounce, options: .speed(1.5), isActive: animateDislike)
                        .accessibilityLabel("Daumen runter")
                }
                .padding()
                
                Button(action: {
                    viewModel.likeAction()
                    animateLike = true
                    print("Like Button getippt! animateLike: \(animateLike)")
                }) {
                    Image(systemName: "hand.thumbsup")
                        .font(.system(size: 50))
                        .symbolEffect(.bounce, options: .speed(1.5), isActive: animateLike)
                        .accessibilityLabel("Daumen hoch")
                }
                .padding()
            }
            Spacer()
        }
        .onChange(of: animateDislike) { oldValue, newValue in
            if newValue {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    if animateDislike {
                        animateDislike = false
                        print("animateDislike zurückgesetzt.")
                    }
                }
            }
        }
        .onChange(of: animateLike) { oldValue, newValue in
            if newValue {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    if animateLike {
                        animateLike = false
                        print("animateLike zurückgesetzt.")
                    }
                }
            }
        }
    }
}


#Preview {
    ContentView()
}
