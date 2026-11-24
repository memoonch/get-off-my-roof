package com.getoffmyroof.screens
{
   import com.getoffmyroof.engine.GameComponents;
   import com.getoffmyroof.levels.GameLevelManager;
   import com.greensock.TweenMax;
   import com.whatthefawk.audio.AudioManager;
   import com.whatthefawk.rewards.achievements.AchievementManager;
   import com.whatthefawk.screens.AScreen;
   import com.whatthefawk.screens.IScreenItem;
   import com.whatthefawk.screens.ScreenManager;
   import com.whatthefawk.utils.Input;
   import flash.events.Event;
   import flash.display.Sprite;
   import flash.display.GradientType;
   import flash.geom.Matrix;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.ByteArray;
   import flash.events.MouseEvent;
   import fog.as3.FogDevAPI;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol363")]
   public class MainScreen extends AScreen
   {
      
      private var menuLayer:Sprite;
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
      

      private function addMenuArt(index:int,x:Number,y:Number,w:Number,h:Number) : void
      {
         var art:Sprite;
         if(index==0)art=new fog.as3.FogDevPreloader_LogoStill();
         else if(index==1)art=new fog.as3.FogDevPreloader_LogoSpin();
         else art=new fog.as3.assets.LogoFly_LogoFlySprite();
         this.menuLayer.addChild(art);
         var scale:Number=Math.min(w/art.width,h/art.height);art.scaleX=art.scaleY=scale;
         art.x=x+(w-art.width)/2;art.y=y+(h-art.height)/2;art.mouseEnabled=false;art.mouseChildren=false;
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
         panel.graphics.lineStyle(1.4,0xFFF5DA,0.9);panel.graphics.drawRoundRect(4,4,w-8,h-8,wood?20:15);
         if(wood){panel.graphics.lineStyle(0.8,0x8C4D1B,0.23);for(var gy:int=20;gy<h;gy+=26){panel.graphics.moveTo(7,gy);panel.graphics.curveTo(w*0.6,gy+6,w-7,gy-2);}}
      }

      private function menuIcon(kind:int) : Sprite
      {
         var icon:Sprite=new Sprite();icon.graphics.lineStyle(2.2,0x653713);icon.graphics.beginFill(kind==1?0x855233:kind==4?0xA7A7A7:0xF6B62E);
         if(kind==0){icon.graphics.moveTo(0,0);icon.graphics.lineTo(40,23);icon.graphics.lineTo(0,46);icon.graphics.lineTo(0,0);}
         if(kind==1){icon.graphics.drawCircle(17,9,8);icon.graphics.endFill();icon.graphics.beginFill(0x855233);icon.graphics.drawRoundRect(2,21,30,17,15);}
         if(kind==2){icon.graphics.endFill();icon.graphics.beginFill(0xC94F31);icon.graphics.moveTo(7,23);icon.graphics.lineTo(4,39);icon.graphics.lineTo(14,34);icon.graphics.lineTo(20,40);icon.graphics.lineTo(26,23);icon.graphics.endFill();icon.graphics.beginFill(0xF6B62E);icon.graphics.drawCircle(17,16,15);icon.graphics.endFill();var star:Sprite=com.getoffmyroof.rendering.PlayerUIRenderer.makeHudSprite(2,24);star.x=5;star.y=4;icon.addChild(star);}
         if(kind==3){icon.graphics.drawRoundRect(2,12,31,28,6);icon.graphics.moveTo(10,14);icon.graphics.lineTo(10,6);icon.graphics.curveTo(17,-5,25,6);icon.graphics.lineTo(25,14);}
         if(kind==4){for(var i:int=0;i<32;i++){var angle:Number=i*Math.PI/16;var radius:Number=int(i/2)%2==0?19:15;var px:Number=19+Math.cos(angle)*radius;var py:Number=20+Math.sin(angle)*radius;if(i==0)icon.graphics.moveTo(px,py);else icon.graphics.lineTo(px,py);}icon.graphics.lineTo(38,20);icon.graphics.endFill();icon.graphics.beginFill(0xFFF0D1);icon.graphics.drawCircle(19,20,7);}
         icon.graphics.endFill();return icon;
      }

      private function addMenuButton(value:String,kind:int,y:Number,h:Number,handler:Function) : void
      {
         var button:Sprite=new com.getoffmyroof.ui.GameButton();button.x=570;button.y=y;button.buttonMode=true;button.mouseChildren=false;
         this.drawMenuPlate(button,260,h,false,0,kind==0);this.menuLayer.addChild(button);
         var icon:Sprite=this.menuIcon(kind);icon.x=kind==0?20:12;icon.y=kind==0?26:10;button.addChild(icon);
         this.menuText(button,value,kind==0?65:49,kind==0?20:15,kind==0?185:207,kind==0?43:20);
         var self:MainScreen=this;
         button.addEventListener(MouseEvent.ROLL_OVER,function(event:MouseEvent):void{self.drawMenuPlate(button,260,h,false,1,kind==0);});
         button.addEventListener(MouseEvent.ROLL_OUT,function(event:MouseEvent):void{self.drawMenuPlate(button,260,h,false,0,kind==0);});
         button.addEventListener(MouseEvent.MOUSE_DOWN,function(event:MouseEvent):void{self.drawMenuPlate(button,260,h,false,2,kind==0);});
         button.addEventListener(MouseEvent.MOUSE_UP,function(event:MouseEvent):void{self.drawMenuPlate(button,260,h,false,1,kind==0);});
         button.addEventListener(MouseEvent.CLICK,handler,false,0,true);this.nativeButtons.push({button:button,handler:handler});
      }

      private function createRemasteredMenu() : void
      {
         stop();for(var i:int=0;i<numChildren;i++)getChildAt(i).visible=false;
         this.menuLayer=new Sprite();addChild(this.menuLayer);
         this.menuLayer.graphics.beginFill(0x3E9BD7);this.menuLayer.graphics.drawRect(0,0,853.3333333,480);this.menuLayer.graphics.endFill();
         this.addMenuArt(0,0,0,853.3333333,480);
         this.addMenuArt(2,8,9,280,162);
         this.menuLayer.graphics.beginFill(0x3C3024,0.22);this.menuLayer.graphics.drawEllipse(106,465,145,10);this.menuLayer.graphics.endFill();
         this.addMenuArt(1,84,230,200,245);
         var panel:Sprite=new Sprite();panel.x=555;panel.y=12;this.drawMenuPlate(panel,290,456,true);this.menuLayer.addChild(panel);
         this.addMenuButton("PLAY",0,46,98,this.onPlayGameClick);
         this.addMenuButton("PLAYER SETUP",1,165,60,this.onPlayerSetupClick);
         this.addMenuButton("ACHIEVEMENTS",2,235,60,this.onAchievementsClick);
         this.addMenuButton("ITEM SHOP",3,305,60,this.onItemShopClick);
         this.addMenuButton("OPTIONS",4,375,60,this.onOptionsClick);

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

