package;

import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.math.FlxMath;

class OptionsState extends FlxState {
    public static var scrollSpeed:Float = 1.0; 
    public static var botplay:Bool = false;
    public static var songRate:Float = 1.0;
    public static var noteSpacing:Int = 220;
    public static var spamMode:Bool = false;

    var title:FlxText;
    var line1:FlxText;
    var line2:FlxText;
    var line3:FlxText;
    var line4:FlxText;
    var pageHint:FlxText;

    var holdTime:Float = 0;
    var curPage:String = "NORMAL"; 

    override public function create():Void {
        super.create();
        
        // title Y moved up slightly
        title = new FlxText(0, 30, FlxG.width, "GAMEPLAY CHANGERS", 32).setFormat(null, 32, FlxColor.WHITE, CENTER);
        add(title);

        // Adjusted Y spacing (60px gaps) to prevent overlap
        line1 = new FlxText(0, 140, FlxG.width, "", 24).setFormat(null, 24, FlxColor.WHITE, CENTER);
        add(line1);

        line2 = new FlxText(0, 200, FlxG.width, "", 24).setFormat(null, 24, FlxColor.WHITE, CENTER);
        add(line2);

        line3 = new FlxText(0, 260, FlxG.width, "", 24).setFormat(null, 24, FlxColor.WHITE, CENTER);
        add(line3);

        line4 = new FlxText(0, 320, FlxG.width, "", 24).setFormat(null, 24, FlxColor.WHITE, CENTER);
        add(line4);

        // Hints moved lower to clear the Note Spacing line
        pageHint = new FlxText(0, FlxG.height - 130, FlxG.width, "", 18).setFormat(null, 18, FlxColor.YELLOW, CENTER);
        add(pageHint);

        var bottomBar = new FlxText(0, FlxG.height - 70, FlxG.width, "ENTER: Start | ESC: Menu | R: Reset", 20);
        bottomBar.setFormat(null, 20, FlxColor.CYAN, CENTER);
        add(bottomBar);

        updateVisuals();
    }

    override public function update(elapsed:Float):Void {
        super.update(elapsed);

        if (FlxG.keys.justPressed.R) resetSettings();
        if (FlxG.keys.justPressed.E) curPage = "SPAM";
        if (FlxG.keys.justPressed.Q) curPage = "NORMAL";

        if (curPage == "NORMAL") {
            handleNormalControls(elapsed);
        } else {
            handleSpamControls();
        }

        updateVisuals();

        if (FlxG.keys.justPressed.ENTER) FlxG.switchState(new PlayState());
        if (FlxG.keys.justPressed.ESCAPE) FlxG.switchState(new MainState());
    }

    function handleNormalControls(elapsed:Float) {
        if (FlxG.keys.justPressed.B) botplay = !botplay;

        if (FlxG.keys.anyPressed([LEFT, RIGHT, UP, DOWN, O, P])) holdTime += elapsed;
        else holdTime = 0;

        if (FlxG.keys.anyJustPressed([LEFT, RIGHT, UP, DOWN, O, P]) || holdTime > 0.4) {
            if (holdTime > 0.4) holdTime = 0.35; 

            if (FlxG.keys.pressed.RIGHT) scrollSpeed += 0.1;
            if (FlxG.keys.pressed.LEFT) scrollSpeed -= 0.1;
            if (FlxG.keys.pressed.UP) songRate += 0.1;
            if (FlxG.keys.pressed.DOWN) songRate -= 0.1;
            if (FlxG.keys.pressed.P) noteSpacing -= 10;
            if (FlxG.keys.pressed.O) noteSpacing += 10;
        }

        scrollSpeed = FlxMath.roundDecimal(FlxMath.bound(scrollSpeed, 0.1, 5.0), 1);
        songRate = FlxMath.roundDecimal(FlxMath.bound(songRate, 0.5, 100.0), 1);
        noteSpacing = Std.int(FlxMath.bound(noteSpacing, 10, 500));
    }

    function handleSpamControls() {
        if (FlxG.keys.justPressed.G) spamMode = !spamMode;
    }

    function resetSettings() {
        scrollSpeed = 1.0;
        botplay = false;
        songRate = 1.0;
        noteSpacing = 220;
        spamMode = false;
        FlxG.camera.flash(FlxColor.WHITE, 0.2);
    }

    function updateVisuals() {
        if (curPage == "NORMAL") {
            title.text = "GAMEPLAY CHANGERS";
            line1.text = "Scroll Speed: < " + scrollSpeed + " > (LEFT / RIGHT)";
            line2.text = "Botplay: " + (botplay ? "ON (B)" : "OFF (B)");
            line3.text = "Time Rate: < " + songRate + "x > (DOWN / UP)";
            line4.text = "Note Spacing: < " + noteSpacing + "ms > (P / O)";
            pageHint.text = "Press [E] for SPAM PAGE";
            line1.color = FlxColor.WHITE;
        } else {
            title.text = "SPAM SETTINGS";
            line1.text = "Spam Mode: " + (spamMode ? "ENABLED" : "DISABLED") + " (G)";
            line1.color = spamMode ? FlxColor.GREEN : FlxColor.RED;
            line2.text = "WARNING: May Cause Lag!";
            line3.text = ""; // Clear unused lines
            line4.text = "";
            pageHint.text = "Press [Q] for NORMAL PAGE";
        }
    }
}