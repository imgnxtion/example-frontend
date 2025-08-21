import * as Tone from "tone";

// TODO: Implement audio playback controls

let audioPlayer;
let referenceFrequency = 261.63; // C4 in Hz
let originalFrequency = 440; // A4 in Hz
let pitchRatio = referenceFrequency / originalFrequency;

// Function to load and play the audio with pitch shifting
const loadAndPlayAudio = (audioUrl) => {
  // Create a player to load the audio
  audioPlayer = new Tone.Player(audioUrl).toDestination();

  // Apply pitch shifting
  const pitchShift = new Tone.PitchShift(pitchRatio).toDestination();
  audioPlayer.connect(pitchShift); // Connect the player to pitch shift effect

  // Start the audio (pitch-shifted but at the original speed)
  Tone.start();
};

// Event listener for file input (to load an audio file)
const fileInput = document.getElementById("audioFile");
fileInput.addEventListener("change", (event) => {
  const file = event.target.files[0];
  if (file) {
    const reader = new FileReader();
    reader.onload = (e) => {
      const audioUrl = e.target.result;
      loadAndPlayAudio(audioUrl);
    };
    reader.readAsDataURL(file);
  }
});

// Play button event listener to play the tuned audio
const playButton = document.getElementById("playButton");
playButton.addEventListener("click", () => {
  if (audioPlayer) {
    audioPlayer.start();
  }
});
