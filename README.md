# Mindful Mate

Mindful Mate is a calming, student-focused emotional check-in assistant built with Flutter. It provides a quiet space for users to reflect on their day and receive thoughtful, AI-powered affirmations.

![App Design Concept](https://raw.githubusercontent.com/google/generative-ai-docs/main/site/en/tutorials/assets/gemini_logo.png) 

## ✨ Features

*   **AI-Powered Analysis:** Uses Google's Gemini 1.5 Flash model to analyze the emotional tone of your daily reflections.
*   **Thoughtful Affirmations:** Provides empathetic, multi-sentence supportive messages tailored to your current mood.
*   **Personal History:** Securely saves your check-ins to Firebase Firestore so you can reflect on your journey over time.
*   **Privacy First:** Integrated with Firebase Authentication to ensure every user has their own private, secure history.
*   **Elegant Design:** A minimalist, serif-based UI designed to be calming and professional.

## 🚀 Tech Stack

*   **Frontend:** Flutter (Dart)
*   **AI Backend:** Google Generative AI (Gemini API)
*   **Backend & Auth:** Firebase (Authentication & Cloud Firestore)

## 🛠️ Setup & Installation

To run this project locally, you will need to provide your own Google AI API Key.

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/YOUR_USERNAME/mindful_mate.git
    ```
2.  **Get dependencies:**
    ```bash
    flutter pub get
    ```
3.  **Run the app:**
    Replace `YOUR_API_KEY` with your actual key from Google AI Studio.
    ```bash
    flutter run --dart-define=API_KEY=YOUR_API_KEY
    ```

## 📄 License

This project was created as a student emotional check-in assistant.
