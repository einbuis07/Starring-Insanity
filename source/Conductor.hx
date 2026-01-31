package;

class Conductor {
    // The Speed of the song
    public static var bpm:Float = 100; 
    
    // How long a single beat lasts in milliseconds
    public static var crochet:Float = 0; 
    
    // The current position of the song in ms
    public static var songPosition:Float = 0; 
    
    // Used to calculate the current beat
    public static var lastSongPos:Float = 0;

    public static function mapBPM(newBPM:Float):Void {
        bpm = newBPM;
        crochet = (60 / bpm) * 1000; // Formula for ms per beat
    }
}