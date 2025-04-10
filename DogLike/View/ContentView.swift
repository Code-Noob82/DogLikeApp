import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = DogViewModel()
    
    @State private var animateDislike = false
    @State private var animateLike = false
    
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
