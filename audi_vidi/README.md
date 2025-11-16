# README.md

# Audi Vidi

## Overview

Audi Vidi is a Flutter application designed for mobile platforms that showcases various multimedia functionalities, including video and audio playback, image scaling, and broadcast receiver capabilities. This project serves as an educational tool for mobile application development.

## Features

- **Home Screen**: Introduction to the application.
- **Broadcast Receiver**: Demonstrates custom and system broadcast receivers.
- **Image Scale**: Allows users to pinch to zoom and drag to pan images.
- **Video Player**: Plays video files with play/pause functionality.
- **Audio Player**: Plays audio tracks with play/pause functionality.

## Setup Instructions

1. **Clone the Repository**:
   ```bash
   git clone <repository-url>
   cd audi_vidi
   ```

2. **Install Dependencies**:
   Make sure you have Flutter installed on your machine. Run the following command to install the required packages:
   ```bash
   flutter pub get
   ```

3. **Update `pubspec.yaml`**:
   Ensure that the following dependencies are included in your `pubspec.yaml` file:
   ```yaml
   dependencies:
     flutter:
       sdk: flutter
     video_player: ^2.2.10
     audioplayers: ^0.20.1
   ```

4. **Run the Application**:
   Use the following command to run the application on your device or emulator:
   ```bash
   flutter run
   ```

## Usage

- Navigate through the application using the drawer menu.
- Explore the different functionalities, including broadcasting messages, scaling images, and playing audio and video tracks.

## Notes

- Ensure that you have the necessary permissions set up for audio and video playback on both Android and iOS platforms.
- For actual video and audio playback, ensure that you have valid media files or URLs.

## License

This project is licensed under the MIT License. See the LICENSE file for more details.