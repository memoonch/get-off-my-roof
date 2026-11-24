package com.getoffmyroof.ui
{
   import com.getoffmyroof.rewards.LevelRewards;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import flash.geom.ColorTransform;
   import flash.text.TextField;
   
   public class GameLevelButton extends GameButton
   {
      
      private var nextBorder:Sprite;
      public var mc_icon:MovieClip;
      
      private var m_debugLevel:Boolean;
      
      public var silver_medal:MovieClip;
      
      private var m_title:String;
      
      public var txt_title:TextField;
      
      private var m_levelID:String;
      
      public var star_medal:MovieClip;
      
      public var bronze_medal:MovieClip;
      
      public var gold_medal:MovieClip;
      
      private var m_iconFrame:int;
      
      private var m_medal:int;
      
      private var m_isLocked:Boolean;
      
      private var m_id:String;
      
      public function GameLevelButton()
      {
         super();
         feedbackShadow=false;
      }
      
      public function init(param1:GameLevelButtonParams) : void
      {
         this.m_id = param1.id;
         this.m_title = param1.title;
         this.m_levelID = param1.levelID;
         this.m_medal = param1.medal;
         this.m_iconFrame = param1.iconFrame;
         this.m_isLocked = param1.isLocked;
         this.m_debugLevel = param1.debugLevel;
         this.setIcon();
         this.setLock();
         this.setMedal();
         this.setTitle();
         this.buildSkin();
      }
      
      private function setTitle() : void
      {
         this.txt_title.htmlText = "<b>" + this.m_title + "</b>";
      }
      
      public function get id() : String
      {
         return this.m_id;
      }
      
      public function get title() : String
      {
         return this.m_title;
      }
      
      public function get isLocked() : Boolean
      {
         return this.m_isLocked;
      }
      
      public function get levelID() : String
      {
         return this.m_levelID;
      }
      
      public function get debugLevel() : Boolean
      {
         return this.m_debugLevel;
      }
      
      private function setLock() : void
      {
         var _loc1_:ColorTransform = null;
         if(this.m_isLocked && !this.m_debugLevel)
         {
            isEnabled = false;
            buttonMode = false;




         }
      }
      
      private function setMedal() : void
      {
         if(this.m_medal == LevelRewards.GOLD_STAR_MEDAL)
         {
            this.star_medal.alpha = 1;
         }
         if(this.m_medal == LevelRewards.GOLD_MEDAL)
         {
            this.gold_medal.alpha = 1;
         }
         if(this.m_medal == LevelRewards.SILVER_MEDAL)
         {
            this.silver_medal.alpha = 1;
         }
         if(this.m_medal == LevelRewards.BRONZE_MEDAL)
         {
            this.bronze_medal.alpha = 1;
         }
      }
      
      public function get medal() : int
      {
         return this.m_medal;
      }
      
      private function setIcon() : void
      {
         if(this.m_iconFrame != 0)
         {
            this.mc_icon.gotoAndStop(this.m_iconFrame);
         }
         else
         {
            this.mc_icon.stop();
            this.mc_icon.visible = false;
         }
      }

      public function markPlayNext() : void
      {
         if(nextBorder!=null || !isEnabled)return;
         nextBorder=new Sprite();nextBorder.mouseEnabled=false;nextBorder.graphics.lineStyle(3,0xE5A51A);nextBorder.graphics.drawRoundRect(2,2,122,96,13);nextBorder.graphics.lineStyle(1,0xFFF5A5);nextBorder.graphics.drawRoundRect(5,5,116,90,10);addChild(nextBorder);
      }
      public function pulsePlayNext(time:int) : void {if(nextBorder!=null)nextBorder.alpha=0.78+0.22*Math.cos(time*Math.PI/1200);}
      private function freezePortrait(clip:MovieClip) : void
      {
         for each(var label:flash.display.FrameLabel in clip.currentLabels){if(label.name=="IdleAnimationStart"){clip.gotoAndStop(label.name);break;}}
         clip.stop();
         for(var i:int=0;i<clip.numChildren;i++){var child:MovieClip=clip.getChildAt(i) as MovieClip;if(child!=null)this.freezePortrait(child);}
      }
      private function drawSkin(state:int=0) : void
      {
         graphics.clear();graphics.lineStyle(state==1?3:2,0x653713);
         var matrix:Matrix=new Matrix();matrix.createGradientBox(126,100,Math.PI/2);
         graphics.beginGradientFill("linear",state==2?[0xE6BB7D,0xF5D89F]:state==1?[0xFFFBEA,0xFFE0A4]:[0xFFF1D4,0xF3CF95],[1,1],[0,255],matrix);
         graphics.drawRoundRect(0,0,126,100,14);graphics.endFill();graphics.lineStyle(1,0xFFFAE9);graphics.drawRoundRect(3,3,120,94,11);
      }
      private function buildSkin() : void
      {
         stop();
         var portrait:MovieClip=this.mc_icon;this.freezePortrait(portrait);removeChild(portrait);
         while(numChildren>0)removeChildAt(0);
         this.drawSkin();addChild(portrait);
         portrait.transform.colorTransform=new ColorTransform();portrait.scaleX=portrait.scaleY=1;
         var bounds:Rectangle=portrait.getBounds(portrait);var factor:Number=Math.min(88/Math.max(1,bounds.width),65/Math.max(1,bounds.height));
         portrait.scaleX=portrait.scaleY=factor;portrait.x=63-(bounds.x+bounds.width/2)*factor;portrait.y=29-bounds.y*factor;
         var label:TextField=new TextField();label.defaultTextFormat=new flash.text.TextFormat("Roof HUD",19,0x3C210E,true,null,null,null,null,"center");label.embedFonts=true;label.antiAliasType="advanced";label.gridFitType="pixel";label.width=122;label.height=28;label.x=2;label.y=1;label.text=this.m_title;label.mouseEnabled=false;label.selectable=false;addChild(label);
         if(this.m_isLocked && !this.m_debugLevel)
         {
            portrait.alpha=1;label.alpha=1;
            var silhouette:ColorTransform=new ColorTransform();silhouette.color=0x4A2B18;portrait.transform.colorTransform=silhouette;
            var lock:Sprite=new Sprite();lock.x=103;lock.y=78;lock.graphics.lineStyle(2.5,0x653713);lock.graphics.drawRoundRect(2,-8,12,13,10);lock.graphics.beginFill(0xF4BC40);lock.graphics.drawRoundRect(-1,0,18,16,4);lock.graphics.endFill();lock.graphics.beginFill(0x653713);lock.graphics.drawCircle(8,6,2);lock.graphics.drawRect(7,6,2,5);lock.graphics.endFill();addChild(lock);
         }
         else if(this.m_medal!=LevelRewards.NO_MEDAL)
         {
            var medal:Sprite=new Sprite();medal.x=107;medal.y=82;medal.graphics.lineStyle(1.2,0x653713);medal.graphics.beginFill(0xCB6335);medal.graphics.moveTo(-8,0);medal.graphics.lineTo(-11,15);medal.graphics.lineTo(-3,11);medal.graphics.lineTo(3,16);medal.graphics.lineTo(9,1);medal.graphics.endFill();
            medal.graphics.beginFill(this.m_medal==LevelRewards.BRONZE_MEDAL?0xCE9559:this.m_medal==LevelRewards.SILVER_MEDAL?0xC4CFD2:0xF6C343);medal.graphics.drawCircle(0,0,12);medal.graphics.endFill();
            var star:Sprite=com.getoffmyroof.rendering.PlayerUIRenderer.makeHudSprite(2,this.m_medal==LevelRewards.GOLD_STAR_MEDAL?22:16);star.x=this.m_medal==LevelRewards.GOLD_STAR_MEDAL?-11:-8;star.y=star.x;medal.addChild(star);addChild(medal);
         }
      }
      override protected function onRollOver(event:MouseEvent) : void {if(isEnabled){_audioManager.play("ButtonRollover");this.drawSkin(1);}}
      override protected function onRollOut(event:MouseEvent) : void {this.drawSkin();}
      override protected function onMouseDown(event:MouseEvent) : void {if(isEnabled)this.drawSkin(2);}
      override protected function onMouseUp(event:MouseEvent) : void {if(isEnabled)this.drawSkin(1);}
   }
}

