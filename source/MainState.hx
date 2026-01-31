package;

import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;

class MainState extends FlxState {
    override public function create():Void {
        super.create();
        
        var title:FlxText = new FlxText(0, 100, FlxG.width, "STARRING INSANITY", 64);
        title.setFormat(null, 64, FlxColor.WHITE, CENTER);
        add(title);

        var version:FlxText = new FlxText(10, FlxG.height - 30, 0, "v0.0.1", 16);
        add(version);

        var instruction:FlxText = new FlxText(0, FlxG.height / 2, FlxG.width, "PRESS ENTER TO START", 32);
        instruction.setFormat(null, 32, FlxColor.CYAN, CENTER);
        add(instruction);

        // 1. Hide the standard system cursor
        FlxG.mouse.visible = true; 

        // 2. Load your custom image
        // "assets/images/cursor.png" is the standard path
        FlxG.mouse.load("assets/images/cursor.png");
        
        // Optional: If your cursor is off-center, 
        // you can adjust the offset (X, Y)
        // FlxG.mouse.load("assets/images/cursor.png", 1, -5, -5);
    }

    override public function update(elapsed:Float):Void {
        super.update(elapsed);
        if (FlxG.keys.justPressed.ENTER) {
            FlxG.switchState(new OptionsState());
        }
    }
}