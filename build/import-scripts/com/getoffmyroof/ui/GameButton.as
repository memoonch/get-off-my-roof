package com.getoffmyroof.ui
{
   import com.getoffmyroof.engine.GameComponents;
   import com.whatthefawk.audio.AudioManager;
   import flash.display.FrameLabel;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.events.Event;
   import flash.geom.Rectangle;
   import flash.geom.ColorTransform;
   import flash.filters.DropShadowFilter;
   import com.greensock.TweenMax;
   import com.greensock.easing.Quad;
   
   public class GameButton extends MovieClip
   {
      
      public static const UP_FRAME_LABEL:String = "up";
      
      public static const OVER_FRAME_LABEL:String = "over";
      
      public static const DOWN_FRAME_LABEL:String = "down";
      
      protected var _clickSoundID:String = "ButtonClick";
      
      protected var _mouseUpSoundID:String = null;
      
      protected var _mouseDownSoundID:String = null;
      
      protected var _audioManager:AudioManager;
      
      public var isEnabled:Boolean;
      public var feedbackEnabled:Boolean=true;
      public var feedbackShadow:Boolean=true;
      private var feedbackBase:Object;

      private function feedback(event:MouseEvent) : void
      {
         if(!feedbackEnabled || !isEnabled)return;
         // A rollover may interrupt an entrance fade. Never retain its temporary
         // alpha in the saved color transform or leave that fade half finished.
         TweenMax.killTweensOf(this);alpha=1;
         if(feedbackBase==null){var bounds:Rectangle=getBounds(this);feedbackBase={x:x,y:y,sx:scaleX,sy:scaleY,cx:bounds.x+bounds.width/2,cy:bounds.y+bounds.height/2,color:transform.colorTransform,filters:filters};}
         var state:int=event.type==MouseEvent.ROLL_OUT?0:event.type==MouseEvent.MOUSE_DOWN?2:1;
         var factor:Number=state==1?1.035:state==2?0.98:1;
         var color:ColorTransform=feedbackBase.color;
         transform.colorTransform=state==0?color:new ColorTransform(color.redMultiplier,color.greenMultiplier,color.blueMultiplier,color.alphaMultiplier,color.redOffset+(state==1?24:-12),color.greenOffset+(state==1?15:-9),color.blueOffset+(state==1?0:-6),color.alphaOffset);
         if(feedbackShadow)filters=state==1?feedbackBase.filters.concat([new DropShadowFilter(3,90,0x61300F,0.35,4,4,1)]):feedbackBase.filters;
         TweenMax.to(this,0.14,{"scaleX":feedbackBase.sx*factor,"scaleY":feedbackBase.sy*factor,"x":feedbackBase.x-feedbackBase.cx*feedbackBase.sx*(factor-1),"y":feedbackBase.y-feedbackBase.cy*feedbackBase.sy*(factor-1)+(state==2?1:0),"ease":Quad.easeOut,"overwrite":true});
      }

      private function resetFeedback(event:Event) : void
      {
         if(feedbackBase==null)return;
         TweenMax.killTweensOf(this);x=feedbackBase.x;y=feedbackBase.y;scaleX=feedbackBase.sx;scaleY=feedbackBase.sy;transform.colorTransform=feedbackBase.color;filters=feedbackBase.filters;feedbackBase=null;
      }
      
      protected var _rollOutSoundID:String = null;
      
      protected var _rollOverSoundID:String = "ButtonRollover";
      
      public function GameButton()
      {
         super();
         buttonMode = true;
         useHandCursor = true;
         mouseChildren = false;
         this._audioManager = GameComponents.instance.getAudioManager();
         this.isEnabled = true;
         addEventListener(MouseEvent.CLICK,this.onClick,false,0,true);
         addEventListener(MouseEvent.ROLL_OVER,this.onRollOver,false,0,true);
         addEventListener(MouseEvent.ROLL_OUT,this.onRollOut,false,0,true);
         addEventListener(MouseEvent.MOUSE_DOWN,this.onMouseDown,false,0,true);
         addEventListener(MouseEvent.MOUSE_UP,this.onMouseUp,false,0,true);
         addEventListener(MouseEvent.ROLL_OVER,this.feedback,false,0,true);addEventListener(MouseEvent.ROLL_OUT,this.feedback,false,0,true);addEventListener(MouseEvent.MOUSE_DOWN,this.feedback,false,0,true);addEventListener(MouseEvent.MOUSE_UP,this.feedback,false,0,true);addEventListener(Event.REMOVED_FROM_STAGE,this.resetFeedback,false,0,true);
      }
      
      protected function onMouseUp(param1:MouseEvent) : void
      {
         if(!this.isEnabled)
         {
            return;
         }
         if(this._mouseUpSoundID)
         {
            this._audioManager.play(this._mouseUpSoundID);
         }
         if(this.hasLabel(UP_FRAME_LABEL))
         {
            gotoAndStop(UP_FRAME_LABEL);
         }
      }
      
      protected function onRollOver(param1:MouseEvent) : void
      {
         if(!this.isEnabled)
         {
            return;
         }
         if(this._rollOverSoundID)
         {
            this._audioManager.play(this._rollOverSoundID);
         }
         if(this.hasLabel(OVER_FRAME_LABEL))
         {
            gotoAndStop(OVER_FRAME_LABEL);
         }
      }
      
      protected function onClick(param1:MouseEvent) : void
      {
         if(!this.isEnabled)
         {
            return;
         }
         if(this._clickSoundID)
         {
            this._audioManager.play(this._clickSoundID);
         }
      }
      
      protected function onMouseDown(param1:MouseEvent) : void
      {
         if(!this.isEnabled)
         {
            return;
         }
         if(this._mouseDownSoundID)
         {
            this._audioManager.play(this._mouseDownSoundID);
         }
         if(this.hasLabel(DOWN_FRAME_LABEL))
         {
            gotoAndStop(DOWN_FRAME_LABEL);
         }
      }
      
      protected function onRollOut(param1:MouseEvent) : void
      {
         if(!this.isEnabled)
         {
            return;
         }
         if(this._rollOutSoundID)
         {
            this._audioManager.play(this._rollOutSoundID);
         }
         if(this.hasLabel(UP_FRAME_LABEL))
         {
            gotoAndStop(UP_FRAME_LABEL);
         }
      }
      
      protected function hasLabel(param1:String) : Boolean
      {
         var _loc3_:FrameLabel = null;
         var _loc2_:Array = [];
         for each(_loc3_ in currentScene.labels)
         {
            _loc2_.push(_loc3_.name);
         }
         if(_loc2_.indexOf(param1) != -1)
         {
            return true;
         }
         return false;
      }
      
      protected function dispose() : void
      {
         this._audioManager = null;
         removeEventListener(MouseEvent.CLICK,this.onClick);
         removeEventListener(MouseEvent.ROLL_OVER,this.onRollOver);
         removeEventListener(MouseEvent.ROLL_OUT,this.onRollOut);
         removeEventListener(MouseEvent.MOUSE_DOWN,this.onMouseDown);
         removeEventListener(MouseEvent.MOUSE_UP,this.onMouseUp);
      }
   }
}

