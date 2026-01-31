package;

import flixel.FlxSprite;
import flixel.util.FlxColor;

class StrumNote extends FlxSprite {
    public var column:Int = 0;

    public function new(col:Int) {
        super();
        column = col;
        makeGraphic(50, 50, FlxColor.GRAY); 
        y = 50; 
    }

    // THIS FUNCTION MUST BE HERE
    public function press():Void {
        color = FlxColor.CYAN; 
        scale.set(1.1, 1.1); 
    }

    override function update(elapsed:Float) {
        super.update(elapsed);
        
        // Return to grey
        if (color != FlxColor.GRAY) {
            color = FlxColor.interpolate(color, FlxColor.GRAY, elapsed * 8);
        }
        
        // Scale back down
        if (scale.x > 1.0) {
            scale.set(scale.x - elapsed, scale.y - elapsed);
        } else {
            scale.set(1.0, 1.0);
        }

        // The wobble math
        var laneX:Float = 200 + (column * 100);
        var wave:Float = Math.sin(Conductor.songPosition / 150) * 50;
        x = laneX + wave;
    }
}