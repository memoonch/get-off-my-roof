package com.getoffmyroof.screens
{
   import com.getoffmyroof.engine.GameComponents;
   import com.getoffmyroof.levels.GameLevelManager;
   import com.greensock.TweenMax;
   import com.whatthefawk.audio.AudioManager;
   import com.whatthefawk.rewards.achievements.AchievementManager;
   import com.whatthefawk.rendering.GameWorldRenderer;
   import com.whatthefawk.screens.AScreen;
   import com.whatthefawk.screens.IScreenItem;
   import com.whatthefawk.screens.ScreenManager;
   import com.whatthefawk.utils.Input;
   import flash.events.Event;
   import flash.display.Sprite;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.Loader;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.display.GradientType;
   import flash.geom.Matrix;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   import flash.utils.ByteArray;
   import flash.events.MouseEvent;
   import fog.as3.FogDevAPI;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol363")]
   public class MainScreen extends AScreen
   {
      
      private var menuLayer:Sprite;
      private var menuClouds:Array = [];
      private var cloudTime:Number = 0;
      private var roofBirds:Array = [];
      private var roofFeather:Sprite;
      private var homeowner:Sprite;
      private var homeownerLids:Sprite;
      private var playHovered:Boolean = false;
      private var nativeButtons:Array = [];
      public var btn_credits:btn_credits_class;
      
      private var m_audioManager:AudioManager;
      
      private var m_screenManager:ScreenManager;
      
      private var m_achievementManager:AchievementManager;
      
      public var btn_play_more_games:btn_play_more_games_class;
      
      public var btn_player_setup:btn_player_setup_class;
      
      public var btn_achievements:btn_achievements_class;
      
      private var m_gameLevelManager:GameLevelManager;
      
      public var btn_play:btn_play_class;
      
      public var btn_add_to_website:btn_add_to_website_class;
      
      public var btn_options:btn_options_class;
      
      public var btn_item_shop:btn_item_shop_class;
      
      public function MainScreen(param1:IScreenItem = null)
      {
         super(param1);
         this.m_audioManager = GameComponents.instance.getAudioManager();
         this.m_screenManager = GameComponents.instance.getScreenManager();
         this.m_gameLevelManager = GameComponents.instance.getComponent("GameLevelManager");
         this.m_achievementManager = GameComponents.instance.getComponent("AchievementManager");
         this.initButtons();
         this.createRemasteredMenu();
      }
      
      private function onItemShopClick(param1:Event) : void
      {
         this.m_screenManager.setScreen("ItemShopScreen");
      }
      
      private function handleInput() : void
      {
         var _loc1_:Input = Input.instance;
      }
      
      private function onPlayGameClick(param1:Event = null) : void
      {
         this.m_screenManager.setScreen("LevelSelectScreen");
      }
      
      private function onPlayerSetupClick(param1:Event) : void
      {
         this.m_screenManager.setScreen("PlayerSetupScreen");
      }
      
      private function onCreditsClick(param1:Event) : void
      {
         this.m_screenManager.setScreen("CreditsScreen");
      }
      
      private function initButtons() : void
      {
         this.btn_play.addEventListener(MouseEvent.CLICK,this.onPlayGameClick,false,0,true);
         this.btn_player_setup.addEventListener(MouseEvent.CLICK,this.onPlayerSetupClick,false,0,true);
         this.btn_achievements.addEventListener(MouseEvent.CLICK,this.onAchievementsClick,false,0,true);
         this.btn_item_shop.addEventListener(MouseEvent.CLICK,this.onItemShopClick,false,0,true);
         this.btn_options.addEventListener(MouseEvent.CLICK,this.onOptionsClick,false,0,true);
         this.btn_credits.addEventListener(MouseEvent.CLICK,this.onCreditsClick,false,0,true);
         this.btn_play_more_games.addEventListener(MouseEvent.CLICK,this.onPlayMoreGamesClick,false,0,true);
         this.btn_add_to_website.addEventListener(MouseEvent.CLICK,this.onAddToWebsiteClick,false,0,true);
         TweenMax.from(this.btn_play,0.5,{
            "alpha":0,
            "delay":0
         });
         TweenMax.from(this.btn_player_setup,0.5,{
            "alpha":0,
            "delay":0.2
         });
         TweenMax.from(this.btn_achievements,0.5,{
            "alpha":0,
            "delay":0.4
         });
         TweenMax.from(this.btn_item_shop,0.5,{
            "alpha":0,
            "delay":0.6
         });
         TweenMax.from(this.btn_options,0.5,{
            "alpha":0,
            "delay":0.8
         });
         TweenMax.from(this.btn_credits,0.5,{
            "alpha":0,
            "delay":1
         });
         TweenMax.from(this.btn_play_more_games,0.5,{
            "alpha":0,
            "delay":1.2
         });
         TweenMax.from(this.btn_add_to_website,0.5,{
            "alpha":0,
            "delay":1.4
         });
      }
      
      private function onPlayMoreGamesClick(param1:Event) : void
      {
         var _loc2_:FogDevAPI = GameComponents.instance.getComponent("FogAPI");
         _loc2_.Tracking.GotoURL("http://www.freeonlinegames.com/tag/Arcade_Games");
      }
      
      override public function update(param1:int) : void
      {
         super.update(param1);
         this.handleInput();
         this.cloudTime += param1/1000;
         for each(var cloud:Object in this.menuClouds)
         {
            cloud.art.x = cloud.origin+cloud.range*Math.sin(this.cloudTime*cloud.speed+cloud.phase);
         }
         this.animateMenuCharacters();
         this.animateRoofFeather();
      }

      private function animateRoofFeather() : void
      {
         // Release a feather just as the middle bird reaches the top of its hop.
         var age:Number = (this.cloudTime - 1.5) % (2*Math.PI/0.72);
         this.roofFeather.visible = age >= 0 && age < 3.1;
         if(!this.roofFeather.visible)return;

         this.roofFeather.x = 405 + 39*age + 8*Math.sin(4*age);
         this.roofFeather.y = 133 + 8*age + 5*age*age + 3*Math.sin(5*age);
         this.roofFeather.rotation = 21*age + 24*Math.sin(5*age);
         this.roofFeather.scaleX = 0.72 + 0.28*Math.cos(7*age);
         this.roofFeather.alpha = 0.78*Math.min(1,age*7,(3.1-age)*1.6);
      }

      private function animateMenuCharacters() : void
      {
         var time:Number = this.cloudTime;
         var peck:Number = Math.pow(Math.max(0,Math.sin(time*1.35+0.4)),20);
         var shuffle:Number = Math.pow(Math.max(0,Math.sin(time*1.02+2)),24);
         var hop:Number = Math.pow(Math.max(0,Math.sin(time*0.72+0.5)),28);
         var reaction:Number = Math.pow(Math.max(0,Math.sin(time*0.72+0.34)),12);
         this.roofBirds[0].rotation = 1.5*Math.sin(time*2.4)+12*peck;
         this.roofBirds[0].scaleY = 1-0.12*peck;
         this.roofBirds[1].y = 145-6*hop;
         this.roofBirds[1].scaleX = 1+0.08*hop;
         this.roofBirds[1].scaleY = 1-0.05*hop;
         this.roofBirds[2].x = 464+5*shuffle;
         this.roofBirds[2].y = 157-shuffle;
         this.roofBirds[2].rotation = -2*Math.sin(time*2+1)-5*shuffle-(this.playHovered?5:0);
         this.homeowner.rotation = 0.6*Math.sin(time*1.65)-2.4*reaction;
         this.homeowner.scaleY = 1+0.007*Math.sin(time*1.65);
         this.homeownerLids.visible = (time+1.1)%4.7<0.13;
         var playButton:Object = this.nativeButtons[0];
         playButton.art.y = playButton.artY - (this.playHovered ? 3 : 0);
      }
      
      private function onAchievementsClick(param1:Event) : void
      {
         this.m_screenManager.setScreen("AchievementsScreen");
      }
      
      override public function dispose() : void
      {
         for each(var record:Object in this.nativeButtons)record.button.removeEventListener(MouseEvent.CLICK,record.handler);
         this.nativeButtons=[];
         if(this.menuLayer!=null && this.menuLayer.parent!=null)this.menuLayer.parent.removeChild(this.menuLayer);
         this.menuLayer=null;
         this.menuClouds=[];
         this.roofBirds=[];
         this.roofFeather=null;
         this.homeowner=null;
         this.homeownerLids=null;
         this.m_audioManager = null;
         this.m_screenManager = null;
         this.m_gameLevelManager = null;
         this.btn_play.removeEventListener(MouseEvent.CLICK,this.onPlayGameClick);
         this.btn_player_setup.removeEventListener(MouseEvent.CLICK,this.onPlayerSetupClick);
         this.btn_achievements.removeEventListener(MouseEvent.CLICK,this.onAchievementsClick);
         this.btn_item_shop.removeEventListener(MouseEvent.CLICK,this.onItemShopClick);
         this.btn_options.removeEventListener(MouseEvent.CLICK,this.onOptionsClick);
         this.btn_credits.removeEventListener(MouseEvent.CLICK,this.onCreditsClick);
         this.btn_play_more_games.removeEventListener(MouseEvent.CLICK,this.onPlayMoreGamesClick);
         this.btn_add_to_website.removeEventListener(MouseEvent.CLICK,this.onAddToWebsiteClick);
         super.dispose();
      }
      
      private function onAddToWebsiteClick(param1:Event) : void
      {
         var _loc2_:FogDevAPI = GameComponents.instance.getComponent("FogAPI");
         _loc2_.Tracking.GotoURL(_loc2_.Tracking.FGFYWURL);
      }
      

      private function addMenuArt(index:int,x:Number,y:Number,w:Number,h:Number) : Sprite
      {
         var art:Sprite;
         if(index==0)art=new fog.as3.FogDevAssets_MiniLogoClass();
         else if(index==1)art=new fog.as3.FogDevPreloader_LogoSpin();
         else art=new fog.as3.assets.LogoFly_LogoFlySprite();
         this.menuLayer.addChild(art);
         var scale:Number=Math.min(w/art.width,h/art.height);art.scaleX=art.scaleY=scale;
         art.x=x+(w-art.width)/2;art.y=y+(h-art.height)/2;art.mouseEnabled=false;art.mouseChildren=false;
         return art;
      }

      private function menuText(parent:Sprite,value:String,x:Number,y:Number,w:Number,size:int) : TextField
      {
         var text:TextField=new TextField();text.defaultTextFormat=new TextFormat("Roof HUD",size,0x3C210E,true,null,null,null,null,"center");
         text.embedFonts=true;text.antiAliasType="advanced";text.gridFitType="pixel";text.width=w;text.height=size*2+8;text.x=x;text.y=y;text.text=value;text.selectable=false;text.mouseEnabled=false;parent.addChild(text);return text;
      }

      private function drawMenuPlate(panel:Sprite,w:Number,h:Number,wood:Boolean,state:int=0,primary:Boolean=false) : void
      {
         var matrix:Matrix=new Matrix();matrix.createGradientBox(w,h,Math.PI/2);
         panel.graphics.clear();panel.graphics.lineStyle(2.5,0x61300F);
         var colors:Array=wood?[0xEEA64F,0xBE712B]:primary?[0xFFF1AD,0xF6C653]:[0xFFF1D4,0xF6D29A];
         if(state==1)colors=primary?[0xFFF7CA,0xFFDC78]:[0xFFFAE9,0xFFE3B3];
         if(state==2)colors=[0xE8BA74,0xF6D399];
         panel.graphics.beginGradientFill(GradientType.LINEAR,colors,[1,1],[0,255],matrix);panel.graphics.drawRoundRect(0,0,w,h,wood?26:20);panel.graphics.endFill();
         if(wood){panel.graphics.lineStyle(0.8,0x8C4D1B,0.23);for(var gy:int=20;gy<h;gy+=26){panel.graphics.moveTo(7,gy);panel.graphics.curveTo(w*0.6,gy+6,w-7,gy-2);}}
      }

      private function loadButtonArtwork() : void
      {
         var encoded:String = "__MENU_BUTTON_ART_BASE64__";
         var alphabet:String = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
         var bytes:ByteArray = new ByteArray();
         var value:uint = 0;
         var bits:int = 0;
         for(var i:int=0; i<encoded.length; i++)
         {
            var digit:int = alphabet.indexOf(encoded.charAt(i));
            if(digit<0)continue;
            value = (value<<6)|digit;
            bits += 6;
            if(bits>=8)
            {
               bits -= 8;
               bytes.writeByte((value>>bits)&255);
            }
         }
         bytes.position = 0;
         var loader:Loader = new Loader();
         loader.contentLoaderInfo.addEventListener(Event.COMPLETE,function(event:Event):void
         {
            var atlas:BitmapData = Bitmap(loader.content).bitmapData;
            for(var kind:int=0; kind<nativeButtons.length; kind++)
            {
               var art:Bitmap = nativeButtons[kind].art;
               if(art == null)continue;
               var frame:BitmapData = new BitmapData(96,96,true,0);
               frame.copyPixels(atlas,new Rectangle(kind*96,0,96,96),new Point());
               art.bitmapData = frame;
               art.scaleX = art.scaleY = (kind==0?65:47)/96;
            }
            for(var bird:int=0; bird<roofBirds.length; bird++)
            {
               var birdFrame:BitmapData = new BitmapData(160,150,true,0);
               birdFrame.copyPixels(atlas,new Rectangle(bird*160,96,160,150),new Point());
               var body:Bitmap = Bitmap(roofBirds[bird].getChildAt(0));
               body.bitmapData = birdFrame;
            }
            loader.unload();
         });
         loader.loadBytes(bytes);
      }

      private function addMenuButton(value:String,kind:int,y:Number,h:Number,handler:Function) : void
      {
         var button:Sprite=new com.getoffmyroof.ui.GameButton();button.x=570;button.y=y;button.buttonMode=true;button.mouseChildren=false;
         this.drawMenuPlate(button,260,h,false,0,kind==0);this.menuLayer.addChild(button);
         var art:Bitmap = null;
         if(kind == 5)
         {
            var gamepad:Sprite = this.makeMoreGamesIcon();
            gamepad.x = 10;
            gamepad.y = (h - 38) * 0.5;
            button.addChild(gamepad);
         }
         else
         {
            art = new Bitmap(null,"auto",true);
            art.x = kind==0?13:9;
            art.y = (h - (kind==0?65:47)) * 0.5;
            button.addChild(art);
         }
         this.menuText(button,value,kind==0?73:53,kind==0?(h-58)*0.5:(h-30)*0.5,kind==0?177:203,kind==0?43:20);
         var self:MainScreen=this;
         button.addEventListener(MouseEvent.ROLL_OVER,function(event:MouseEvent):void{if(kind==0)self.playHovered=true;self.drawMenuPlate(button,260,h,false,1,kind==0);});
         button.addEventListener(MouseEvent.ROLL_OUT,function(event:MouseEvent):void{if(kind==0)self.playHovered=false;self.drawMenuPlate(button,260,h,false,0,kind==0);});
         button.addEventListener(MouseEvent.MOUSE_DOWN,function(event:MouseEvent):void{self.drawMenuPlate(button,260,h,false,2,kind==0);});
         button.addEventListener(MouseEvent.MOUSE_UP,function(event:MouseEvent):void{self.drawMenuPlate(button,260,h,false,1,kind==0);});
         button.addEventListener(MouseEvent.CLICK,handler,false,0,true);this.nativeButtons.push({button:button,handler:handler,art:art,artY:art == null ? 0 : art.y});
      }

      private function addMenuCloud(x:Number,y:Number,scale:Number,range:Number,speed:Number,phase:Number) : void
      {
         var art:Sprite = GameWorldRenderer.createCloud(x,y,scale);
         this.menuClouds.push({art:art,origin:x,range:range,speed:speed,phase:phase});
         this.menuLayer.addChild(art);
      }

      private function createRemasteredMenu() : void
      {
         stop();for(var i:int=0;i<numChildren;i++)getChildAt(i).visible=false;
         this.menuLayer=new Sprite();addChild(this.menuLayer);
         this.menuLayer.graphics.beginFill(0x3E9BD7);this.menuLayer.graphics.drawRect(0,0,853.3333333,480);this.menuLayer.graphics.endFill();
         this.addMenuArt(0,0,0,853.3333333,480);
         this.addMenuCloud(22,177,0.95,21,0.19,0);
         this.addMenuCloud(290,30,0.76,24,0.22,0.6);
         this.addMenuCloud(441,10,1.12,25,0.17,0.2);
         this.addRoofBird(309,167,530,201);
         this.addRoofBird(390,145,681,143);
         this.addRoofBird(464,157,860,177);
         this.addRoofFeather();
         this.addMenuArt(2,8,9,280,162);
         this.menuLayer.graphics.beginFill(0x3C3024,0.22);this.menuLayer.graphics.drawEllipse(106,465,145,10);this.menuLayer.graphics.endFill();
         this.addHomeowner();
         var panel:Sprite=new Sprite();panel.x=555;panel.y=12;this.drawMenuPlate(panel,290,456,true);this.menuLayer.addChild(panel);
         this.addMenuButton("PLAY",0,31,79,this.onPlayGameClick);
         this.addMenuButton("PLAYER SETUP",1,120,60,this.onPlayerSetupClick);
         this.addMenuButton("ACHIEVEMENTS",2,187,60,this.onAchievementsClick);
         this.addMenuButton("ITEM SHOP",3,254,60,this.onItemShopClick);
         this.addMenuButton("OPTIONS",4,321,60,this.onOptionsClick);
         this.addMenuButton("PLAY MORE GAMES",5,388,60,this.onMoreGamesClick);
         this.addVersionBadge();
         this.loadButtonArtwork();

      }

      private function onMoreGamesClick(event:MouseEvent) : void
      {
         navigateToURL(new URLRequest("https://www.freeonlinegames.com/?utm_source=games&utm_medium=get-Off-My-Roof"),"_blank");
      }

      private function makeMoreGamesIcon() : Sprite
      {
         var icon:Sprite = new Sprite();
         var shade:Matrix = new Matrix();
         shade.createGradientBox(43,30,Math.PI/2,0,5);
         icon.graphics.lineStyle(2.2,0x573019);
         icon.graphics.beginGradientFill(GradientType.LINEAR,[0xF8C673,0xC97839],[1,1],[0,255],shade);
         icon.graphics.moveTo(12,6);
         icon.graphics.curveTo(22,9,32,6);
         icon.graphics.curveTo(40,4,42,15);
         icon.graphics.curveTo(48,33,39,34);
         icon.graphics.curveTo(34,35,29,27);
         icon.graphics.lineTo(15,27);
         icon.graphics.curveTo(9,35,4,33);
         icon.graphics.curveTo(-2,31,2,17);
         icon.graphics.curveTo(4,5,12,6);
         icon.graphics.endFill();
         icon.graphics.lineStyle();
         icon.graphics.beginFill(0x533021);
         icon.graphics.drawRoundRect(6,15,13,4,2);
         icon.graphics.drawRoundRect(10.5,10.5,4,13,2);
         icon.graphics.endFill();
         icon.graphics.lineStyle(1,0x533021);
         icon.graphics.beginFill(0xBC4B35);
         icon.graphics.drawCircle(36,14,3.2);
         icon.graphics.endFill();
         icon.graphics.beginFill(0x80904C);
         icon.graphics.drawCircle(30,21,3.2);
         icon.graphics.endFill();
         return icon;
      }

      private function addVersionBadge() : void
      {
         var badge:Sprite = new Sprite();
         badge.x = 12;
         badge.y = 446;
         badge.buttonMode = true;
         badge.mouseChildren = false;
         this.drawMenuPlate(badge,59,22,false);
         this.menuText(badge,"v1.0",0,0,59,14);
         this.menuLayer.addChild(badge);

         var notes:Sprite = new Sprite();
         notes.x = 12;
         notes.y = 305;
         notes.visible = false;
         notes.mouseEnabled = false;
         notes.mouseChildren = false;
         this.drawMenuPlate(notes,236,132,false);
         this.menuText(notes,"What's new in v1.0",10,9,216,17);
         var highlights:Array = [
            "Redesigned menus and HUD",
            "New player and pigeon animations",
            "Sharper weapon art and effects",
            "Widescreen gameplay at 960 x 540"
         ];
         for(var i:int = 0; i < highlights.length; i++)
         {
            var line:TextField = this.menuText(notes,"- " + highlights[i],12,38 + i * 20,212,12);
            var alignment:TextFormat = new TextFormat();
            alignment.align = "left";
            line.setTextFormat(alignment);
         }
         this.menuLayer.addChild(notes);
         badge.addEventListener(MouseEvent.ROLL_OVER,function(event:MouseEvent):void
         {
            notes.visible = true;
            drawMenuPlate(badge,59,22,false,1);
         });
         badge.addEventListener(MouseEvent.ROLL_OUT,function(event:MouseEvent):void
         {
            notes.visible = false;
            drawMenuPlate(badge,59,22,false);
         });
      }

      private function addRoofBird(x:Number,y:Number,sourceX:Number,sourceY:Number) : void
      {
         var pivot:Sprite = new Sprite();
         pivot.x=x;pivot.y=y;pivot.mouseEnabled=false;pivot.mouseChildren=false;
         var bird:Bitmap = new Bitmap(null,"auto",true);
         bird.scaleX=bird.scaleY=480/941;
         bird.x=sourceX*bird.scaleX-x;bird.y=sourceY*bird.scaleY-y;
         pivot.addChild(bird);this.menuLayer.addChild(pivot);this.roofBirds.push(pivot);
      }

      private function addRoofFeather() : void
      {
         var feather:Sprite = new Sprite();
         feather.mouseEnabled=false;
         feather.visible=false;
         feather.graphics.lineStyle(0.9,0x54483D);
         feather.graphics.beginFill(0xC5B9AA);
         feather.graphics.moveTo(-7,5);
         feather.graphics.curveTo(-7,-3,7,-6);
         feather.graphics.curveTo(8,1,1,4);
         feather.graphics.lineTo(0,2);
         feather.graphics.curveTo(-2,5,-7,5);
         feather.graphics.endFill();
         feather.graphics.moveTo(-8,7);
         feather.graphics.curveTo(-3,1,4,-3);
         this.menuLayer.addChild(feather);
         this.roofFeather=feather;
      }

      private function addHomeowner() : void
      {
         var art:Sprite = this.addMenuArt(1,84,230,200,245);
         this.homeowner = new Sprite();
         this.homeowner.x=184;this.homeowner.y=472;
         this.homeowner.mouseEnabled=false;this.homeowner.mouseChildren=false;
         this.menuLayer.addChild(this.homeowner);
         art.x-=this.homeowner.x;art.y-=this.homeowner.y;
         this.homeowner.addChild(art);
         this.homeownerLids = new Sprite();
         this.homeownerLids.visible=false;
         this.homeownerLids.graphics.lineStyle(4,0x22160D);
         this.homeownerLids.graphics.beginFill(0xFDA656);
         this.homeownerLids.graphics.moveTo(225,184);
         this.homeownerLids.graphics.lineTo(294,166);
         this.homeownerLids.graphics.curveTo(312,209,267,219);
         this.homeownerLids.graphics.curveTo(234,225,225,184);
         this.homeownerLids.graphics.moveTo(300,164);
         this.homeownerLids.graphics.lineTo(351,139);
         this.homeownerLids.graphics.curveTo(365,160,357,176);
         this.homeownerLids.graphics.curveTo(316,201,300,164);
         this.homeownerLids.graphics.endFill();
         art.addChild(this.homeownerLids);
      }

      private function onOptionsClick(param1:Event) : void
      {
         this.m_screenManager.addChildScreen("OptionsScreen",this);
         getChildScreen("OptionsScreen").addEventListener(Event.CLOSE,this.onOptionsScreenClose,false,0,true);
      }
      
      private function onOptionsScreenClose(param1:Event) : void
      {
         getChildScreen("OptionsScreen").removeEventListener(Event.CLOSE,this.onOptionsScreenClose);
         this.m_screenManager.removeChildScreen("OptionsScreen",this);
      }
   }
}

