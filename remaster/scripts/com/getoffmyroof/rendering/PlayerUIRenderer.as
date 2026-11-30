package com.getoffmyroof.rendering
{
   import com.getoffmyroof.assets.Assets;
   import com.getoffmyroof.controllers.PlayerController;
   import com.getoffmyroof.engine.GameComponents;
   import com.getoffmyroof.entity.Player;
   import com.getoffmyroof.entity.PlayerEvent;
   import com.getoffmyroof.inventory.Equipment;
   import com.getoffmyroof.inventory.Inventory;
   import com.getoffmyroof.inventory.Item;
   import com.getoffmyroof.rewards.RewardSystem;
   import com.getoffmyroof.ui.PlayerUI;
   import com.whatthefawk.entity.Entity;
   import com.whatthefawk.entity.GameCamera;
   import com.whatthefawk.rendering.ARenderer;
   import com.whatthefawk.utils.SpriteUtil;
   import com.whatthefawk.utils.TimeUtil;
   import com.whatthefawk.weapons.WeaponSystem;
   import com.whatthefawk.weapons.WeaponSystemEvent;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.utils.getDefinitionByName;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.geom.Rectangle;
   import flash.geom.Point;
   import flash.geom.Matrix;
   import flash.display.GradientType;
   import flash.text.AntiAliasType;
   import flash.text.GridFitType;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.Loader;
   import flash.utils.ByteArray;
   import flash.filters.ColorMatrixFilter;
   
   public class PlayerUIRenderer extends ARenderer
   {
      
      private static var data:Array = [null,null,null,null];
      private static var loaders:Array = [];
      private static var started:Boolean = false;
      private static var iconsStarted:Boolean = false;
      private static var pointsCoinStarted:Boolean = false;
      private static var iconFrames:Array = [];
      private var m_hud:Sprite;
      private var m_hearts:Array = [];
      private var m_napkins:Array = [];
      private var m_statValues:Array = [];
      private var m_slots:Array = [];
      private var m_selectedSlot:int = 1;
      private var m_meleeWell:Sprite;
      private var m_comboBadge:Sprite;
      private var m_comboValue:TextField;
      private var m_comboTimer:Sprite;
      public var m_playerInfo:MovieClip;
      
      public var m_playerUI:PlayerUI;
      
      public var m_playerUIMovieClip:MovieClip;
      
      public var m_globalInventory:Inventory;
      
      public var m_playerWetnaps:MovieClip;
      
      public var m_playerController:PlayerController;
      
      public var m_playerFace:MovieClip;
      
      public var m_playerHealth:MovieClip;
      
      public function PlayerUIRenderer(param1:Entity, param2:GameCamera, param3:DisplayObjectContainer, param4:Object = null)
      {
         super(param1,param2,param3,param4);
         this.m_globalInventory = GameComponents.instance.getComponent("GlobalInventory");
         this.m_playerController = GameComponents.instance.getComponent("PlayerController");
         this.m_playerUI = param1 as PlayerUI;
         this.m_playerUIMovieClip = new param4.movieClip();
         this.m_playerInfo = this.m_playerUIMovieClip.player_info;
         // Renderer translates the world by 106 2/3; move the sidebar the rest.
         this.m_playerInfo.x += 106.6666667;
         this.m_playerFace = this.m_playerInfo.face;
         this.m_playerHealth = this.m_playerInfo.health;
         this.m_playerWetnaps = this.m_playerInfo.wetnaps;
         _container.addChild(this.m_playerUIMovieClip);
         this.setupWeaponDisplay();
         var _loc5_:Player = this.m_playerController.player;
         var _loc6_:WeaponSystem = _loc5_.primaryWeaponSystem;
         var _loc7_:WeaponSystem = _loc5_.secondaryWeaponSystem;
         _loc5_.addEventListener(PlayerEvent.USE_WETNAP,this.onUseWetnap,false,0,true);
         _loc6_.addEventListener(WeaponSystemEvent.SWITCH_WEAPON,this.onSwitchPrimaryWeapon,false,0,true);
         _loc7_.addEventListener(WeaponSystemEvent.SWITCH_WEAPON,this.onSwitchSecondaryWeapon,false,0,true);
         this.createHud();
      }
      
      private function updateHighCombo() : void
      {
         this.m_playerUIMovieClip.txt_high_combo.text = this.m_playerUI.levelHighCombo;
      }
      
      public function onSwitchSecondaryWeapon(param1:WeaponSystemEvent) : void
      {
         var _loc2_:int = int(param1.data.slot);
         var _loc3_:MovieClip = this.m_playerInfo["projectile_" + _loc2_];
         this.m_playerInfo.projectile_1.gotoAndStop(1);
         this.m_playerInfo.projectile_2.gotoAndStop(1);
         this.m_playerInfo.projectile_3.gotoAndStop(1);
         this.m_playerInfo.projectile_4.gotoAndStop(1);
         this.m_playerInfo.projectile_5.gotoAndStop(1);
         this.m_playerInfo.projectile_6.gotoAndStop(1);
         _loc3_.gotoAndStop(2);
         this.m_selectedSlot = _loc2_;
         this.refreshSelection();
      }
      
      private function updateCombo() : void
      {
         var rewards:RewardSystem = this.m_playerUI.rewardSystem;
         var remaining:Number = 1 - (rewards.timePassed - rewards.timeOfLastKill) / rewards.comboDelay;
         this.m_comboBadge.visible = rewards.currentCombo > 0 && remaining > 0;
         if(this.m_comboBadge.visible)
         {
            var value:String = "x" + this.m_playerUI.levelCombo;
            if(this.m_comboValue.text != value)this.m_comboValue.text = value;
            this.m_comboTimer.scaleX = Math.min(1,remaining);
            this.m_comboBadge.alpha = Math.min(1,remaining*5);
         }
      }

      override public function update(param1:int) : void
      {
         super.update(param1);
         this.updatePlayerStatus();
         this.updateHighCombo();
         this.updatePoints();
         this.updateCombo();
         this.updateTime();
         this.updateWave();
         if(this.m_hud != null)
         {
            this.setValue(0,this.m_playerUI.levelCurrentWave + " / " + this.m_playerUI.levelNumWaves);
            this.setValue(1,TimeUtil.formatTime(this.m_playerUI.levelTime));
            this.setValue(2,String(this.m_playerUI.levelPoints));
            this.setValue(3,String(this.m_playerUI.levelHighCombo));
         }
      }
      
      public function onSwitchPrimaryWeapon(param1:WeaponSystemEvent) : void
      {
         this.refreshMelee();
      }
      
      private function updatePoints() : void
      {
         this.m_playerUIMovieClip.txt_points.text = this.m_playerUI.levelPoints;
      }
      
      override protected function draw() : void
      {
      }
      
      public function setupWeaponDisplay() : void
      {
         var _loc9_:* = undefined;
         var _loc10_:String = null;
         var _loc11_:String = null;
         var _loc12_:Item = null;
         var _loc1_:Equipment = this.m_playerController.equipment;
         var _loc2_:int = this.m_playerController.numProjectileSlots;
         var _loc3_:int = this.m_playerController.maxProjectileSlots;
         var _loc4_:Array = _loc1_.getSlotGroup("projectile");
         this.m_playerInfo.projectile_1.gotoAndStop(2);
         var _loc5_:int = 0;
         while(++_loc5_ <= _loc3_)
         {
            _loc9_ = this.m_playerInfo["projectile_" + _loc5_];
            if(_loc5_ > _loc2_)
            {
               _loc9_.alpha = 0;
               _loc9_.visible = false;
            }
            else
            {
               _loc9_.num.text = _loc5_;
               _loc10_ = _loc4_[_loc5_ - 1];
               _loc11_ = _loc1_.getSlot(_loc10_);
               if(_loc11_)
               {
                  _loc12_ = this.m_globalInventory.getItem(_loc11_);
                  this.addIconToProjectileSlot(new Assets[_loc12_.icon](),_loc5_);
               }
            }
         }
         var _loc6_:String = _loc1_.getSlot("melee");
         var _loc7_:Item = this.m_globalInventory.getItem(_loc6_);
         var _loc8_:Sprite = new Assets[_loc7_.icon]();
         SpriteUtil.fitSpriteInSprite(this.m_playerInfo.melee,_loc8_,5);
      }
      
      private function updatePlayerStatus() : void
      {
         var _loc7_:MovieClip = null;
         var _loc8_:int = 0;
         var _loc9_:MovieClip = null;
         var _loc10_:int = 0;
         var _loc1_:int = this.m_playerUI.player.lifeSystem.life;
         var _loc2_:int = this.m_playerUI.player.lifeSystem.maxLife;
         var _loc3_:int = 1;
         while(_loc3_ <= _loc2_)
         {
            _loc7_ = this.m_playerHealth["health_" + _loc3_];
            _loc8_ = (_loc1_ >= _loc3_) + 1;
            _loc7_.gotoAndStop(_loc8_);
            _loc3_++;
         }
         var _loc4_:int = this.m_playerUI.player.numWetnaps;
         var _loc5_:int = this.m_playerUI.player.maxWetnaps;
         var _loc6_:int = 1;
         while(_loc6_ <= _loc5_)
         {
            _loc9_ = this.m_playerWetnaps["wetnap_" + _loc6_];
            _loc10_ = (_loc4_ >= _loc6_) + 1;
            _loc9_.gotoAndStop(_loc10_);
            _loc6_++;
         }
         for(var heart:int=0;heart<this.m_hearts.length;heart++)this.setStatusIcon(this.m_hearts[heart],heart<_loc1_);
         for(var nap:int=0;nap<this.m_napkins.length;nap++)this.setStatusIcon(this.m_napkins[nap],nap<_loc4_);
         this.m_playerFace.gotoAndStop(_loc1_);
      }
      
      override protected function updateViewBox() : void
      {
      }
      
      private function updateWave() : void
      {
         var _loc1_:int = this.m_playerUI.levelCurrentWave;
         var _loc2_:int = this.m_playerUI.levelNumWaves;
         this.m_playerUIMovieClip.txt_wave.text = _loc1_ + " / " + _loc2_;
      }
      
      private function updateTime() : void
      {
         this.m_playerUIMovieClip.txt_time.text = TimeUtil.formatTime(this.m_playerUI.levelTime);
      }
      
      override public function dispose() : void
      {
         if(this.m_hud != null && this.m_hud.parent != null)this.m_hud.parent.removeChild(this.m_hud);
         this.m_hud = null;
         this.m_slots = [];
         this.m_hearts = [];this.m_napkins = [];
         this.m_statValues = [];
         this.m_meleeWell = null;
         this.m_comboBadge = null;
         this.m_comboValue = null;
         this.m_comboTimer = null;
         super.dispose();
         var _loc1_:Player = this.m_playerController.player;
         var _loc2_:WeaponSystem = _loc1_.primaryWeaponSystem;
         var _loc3_:WeaponSystem = _loc1_.secondaryWeaponSystem;
         _loc1_.removeEventListener(PlayerEvent.USE_WETNAP,this.onUseWetnap);
         _loc2_.removeEventListener(WeaponSystemEvent.SWITCH_WEAPON,this.onSwitchPrimaryWeapon);
         _loc3_.removeEventListener(WeaponSystemEvent.SWITCH_WEAPON,this.onSwitchSecondaryWeapon);
         this.m_playerUI = null;
         this.m_playerUIMovieClip = null;
         this.m_playerInfo = null;
         this.m_playerFace = null;
         this.m_playerHealth = null;
         this.m_playerWetnaps = null;
         this.m_globalInventory = null;
         this.m_playerController = null;
      }
      
      public function addIconToProjectileSlot(param1:Sprite, param2:int) : void
      {
         var _loc3_:Sprite = this.getProjectileSlot(param2);
         var _loc4_:DisplayObject = _loc3_.getChildByName("icon");
         if(_loc4_)
         {
            _loc3_.removeChild(_loc4_);
         }
         param1.name = "icon";
         _loc3_.addChild(param1);
      }
      
      public function getProjectileSlot(param1:int) : Sprite
      {
         if(this.m_playerInfo["projectile_" + param1] != null)
         {
            return this.m_playerInfo["projectile_" + param1];
         }
         return null;
      }
      

      private static function loadImage(type:int,encoded:String) : void
      {
         var bytes:ByteArray=new ByteArray();
         var alphabet:String="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
         var value:uint=0;var count:int=0;
         for(var i:int=0;i<encoded.length;i++)
         {
            var digit:int=alphabet.indexOf(encoded.charAt(i));
            if(digit<0)continue;
            value=(value<<6)|digit;count+=6;
            if(count>=8){count-=8;bytes.writeByte((value>>count)&255);}
         }
         bytes.position=0;
         var loader:Loader=new Loader();loaders[type]=loader;
         loader.contentLoaderInfo.addEventListener(Event.COMPLETE,function(event:Event):void
         {
            data[type]=Bitmap(loader.content).bitmapData.clone();
            loader.unload();loaders[type]=null;
         });
         loader.loadBytes(bytes);
      }

      private function makeStatusIcon(type:int,extent:Number,x:Number,y:Number) : Object
      {
         if(!started){started=true;loadImage(0,"__HUD_HEART_BASE64__");loadImage(1,"__HUD_WETNAP_BASE64__");loadImage(2,"__HUD_HEART_SMALL_BASE64__");loadImage(3,"__HUD_WETNAP_SMALL_BASE64__");}
         var sprite:Sprite=new Sprite();sprite.x=x;sprite.y=y;this.m_hud.addChild(sprite);
         return {sprite:sprite,kind:type,size:extent,image:null,state:-1};
      }

      private function setStatusIcon(record:Object,active:Boolean) : void
      {
         var rasterIndex:int=record.kind;
         if(this.m_hud.stage!=null && this.m_hud.stage.displayState=="normal" && data[record.kind+2]!=null)rasterIndex+=2;
         if(record.image==null && data[rasterIndex]!=null)
         {
            var image:Bitmap=new Bitmap(data[rasterIndex],"auto",true);
            image.width=record.size;image.height=record.size;record.sprite.addChild(image);record.image=image;record.rasterIndex=rasterIndex;
         }
         if(record.image!=null && record.rasterIndex!=rasterIndex && data[rasterIndex]!=null){record.image.bitmapData=data[rasterIndex];record.image.width=record.size;record.image.height=record.size;record.rasterIndex=rasterIndex;}
         var state:int=active?1:0;if(record.state==state)return;record.state=state;
         record.sprite.alpha=active?1:0.25;
         record.sprite.filters=active?[]:[new ColorMatrixFilter([0.3,0.59,0.11,0,0,0.3,0.59,0.11,0,0,0.3,0.59,0.11,0,0,0,0,0,1,0])];
      }

      private function plate(x:Number,y:Number,w:Number,h:Number,wood:Boolean = false) : Sprite
      {
         var panel:Sprite = new Sprite();
         panel.x = x;panel.y = y;
         panel.graphics.lineStyle(2,0x653713);
         var matrix:Matrix = new Matrix();
         matrix.createGradientBox(w,h,Math.PI/2);
         panel.graphics.beginGradientFill(GradientType.LINEAR,wood ? [0xEDAA62,0xBB6D2D] : [0xFFF0D1,0xF6D29A],[1,1],[0,255],matrix);
         panel.graphics.drawRoundRect(0,0,w,h,wood ? 20 : 14);
         panel.graphics.endFill();
         if(wood)
         {
            panel.graphics.lineStyle(0.7,0x7B431B,0.22);
            for(var grain:int=20;grain<h;grain+=29){panel.graphics.moveTo(6,grain);panel.graphics.curveTo(w*0.55,grain+4,w-6,grain-1);}
         }
         this.m_hud.addChild(panel);
         return panel;
      }

      private function label(parent:Sprite,text:String,x:Number,y:Number,w:Number,size:int = 12,align:String = "center") : TextField
      {
         var field:TextField = new TextField();
         field.defaultTextFormat = new TextFormat("Roof HUD",size,0x3C210E,true,null,null,null,null,align);
         field.width=w;field.height=size+9;field.x=x;field.y=y;
         field.selectable=false;field.mouseEnabled=false;field.text=text;
         field.embedFonts=true;field.antiAliasType=AntiAliasType.ADVANCED;field.gridFitType=GridFitType.PIXEL;
         parent.addChild(field);return field;
      }

      private function fit(art:DisplayObject,parent:Sprite,x:Number,y:Number,w:Number,h:Number) : void
      {
         parent.addChild(art);
         art.scaleX=1;art.scaleY=1;
         var bounds:Rectangle = art.getBounds(art);
         var scale:Number = Math.min(w/Math.max(1,bounds.width),h/Math.max(1,bounds.height));
         art.scaleX=scale;art.scaleY=scale;
         art.x=x+(w-bounds.width*scale)/2-bounds.x*scale;
         art.y=y+(h-bounds.height*scale)/2-bounds.y*scale;
      }

      public static function makeHudSprite(kind:int,extent:Number) : Sprite
      {
         if(kind==6 && !pointsCoinStarted)
         {
            pointsCoinStarted=true;
            loadImage(6,"__POINTS_COIN_BASE64__");
         }
         if(!iconsStarted)
         {
            iconsStarted=true;
            loadImage(4,"__HUD_ICONS_BASE64__");loadImage(5,"__HUD_ICONS_SMALL_BASE64__");
         }
         var sprite:Sprite=new Sprite();sprite.mouseEnabled=false;sprite.mouseChildren=false;
         var image:Bitmap=new Bitmap(null,"auto",true);sprite.addChild(image);
         var current:int=-1;
         sprite.addEventListener(Event.ENTER_FRAME,function(event:Event):void
         {
            if(kind==6)
            {
               if(current<0 && data[6]!=null)
               {
                  image.bitmapData=data[6];image.width=extent;image.height=extent;current=6;
               }
               return;
            }
            var small:Boolean=sprite.stage==null || sprite.stage.displayState=="normal";
            var source:int=small?5:4;var edge:int=small?32:128;
            if(data[source]==null)return;
            var index:int=(small?6:0)+kind;
            if(current==index)return;
            if(iconFrames[index]==null)
            {
               var frame:BitmapData=new BitmapData(edge,edge,true,0);
               frame.copyPixels(data[source],new Rectangle((kind%3)*edge,int(kind/3)*edge,edge,edge),new Point());
               iconFrames[index]=frame;
            }
            image.bitmapData=iconFrames[index];image.width=extent;image.height=extent;current=index;
         });
         return sprite;
      }

      private function statusIcon(parent:Sprite,kind:int) : void
      {
         var icon:Sprite=kind==2 ? makePointsCoin(27) : makeHudSprite(kind,26);
         icon.x=5;icon.y=10;parent.addChild(icon);
      }

      public static function makePointsCoin(size:Number) : Sprite
      {
         return makeHudSprite(6,size);
      }

      public static function makeRewardBadge(kind:String, size:Number) : Bitmap
      {
         var index:int = kind == "earned" ? 7 : kind == "locked" ? 8 : 9;
         if(data[index] == null && loaders[index] == null)
         {
            loadImage(index,index == 7 ? "__ACHIEVEMENT_EARNED_BASE64__" : index == 8 ? "__ACHIEVEMENT_LOCKED_BASE64__" : "__LEVEL_MEDAL_BASE64__");
         }
         // Pre-filter the artwork at its native 960 x 540 display size.
         var compact:int = index == 9 && size == 32 ? 13 : index + 3;
         if(data[compact] == null && loaders[compact] == null)
         {
            var assets:Array = ["__ACHIEVEMENT_EARNED_COMPACT_BASE64__","__ACHIEVEMENT_LOCKED_COMPACT_BASE64__","__LEVEL_MEDAL_COMPACT_BASE64__","__LEVEL_MEDAL_HIGHLIGHT_BASE64__"];
            loadImage(compact,assets[compact - 10]);
         }
         var badge:Bitmap = new Bitmap(null,"never",true);
         var applyImage:Function = function(event:Event):void
         {
            var fullscreen:Boolean = badge.stage != null && badge.stage.displayState != "normal";
            var image:BitmapData = fullscreen ? data[index] : data[compact];
            if(image == null || badge.bitmapData == image)return;
            badge.bitmapData = image;
            badge.width = badge.height = size;
         };
         badge.addEventListener(Event.ENTER_FRAME,applyImage);
         return badge;
      }

      public static function makeLevelLoadingArt() : Bitmap
      {
         var art:Bitmap = new Bitmap(data[14],"never",true);
         if(data[14] == null)
         {
            if(loaders[14] == null)loadImage(14,"__LEVEL_LOADING_ART_BASE64__");
            loaders[14].contentLoaderInfo.addEventListener(Event.COMPLETE,function(event:Event):void
            {
               art.bitmapData = data[14];
            });
         }
         return art;
      }

      private function createPortrait() : void
      {
         var frame:Sprite = this.plate(736,13,108,107);
         var art:Sprite = new Sprite();
         frame.addChild(art);
         var clip:Sprite = new Sprite();
         clip.graphics.beginFill(0);
         clip.graphics.drawRoundRect(3,3,102,101,11);
         clip.graphics.endFill();
         frame.addChild(clip);
         art.mask = clip;

         var sky:Matrix = new Matrix();
         sky.createGradientBox(146,146,0,-19,-23);
         art.graphics.beginGradientFill(GradientType.RADIAL,[0x65E0FF,0x008BD9],[1,1],[0,255],sky);
         art.graphics.drawRect(0,0,108,107);
         art.graphics.endFill();
         art.graphics.beginFill(0xB0F2FF,0.24);
         for(var ray:int=0;ray<12;ray++)
         {
            var angle:Number = ray*Math.PI/6;
            art.graphics.moveTo(54,52);
            art.graphics.lineTo(54+86*Math.cos(angle),52+86*Math.sin(angle));
            art.graphics.lineTo(54+86*Math.cos(angle+0.22),52+86*Math.sin(angle+0.22));
            art.graphics.lineTo(54,52);
         }
         art.graphics.endFill();

         art.graphics.lineStyle(2,0x294013);
         art.graphics.beginFill(0x507921);
         art.graphics.moveTo(10,107);
         art.graphics.curveTo(12,82,41,82);
         art.graphics.lineTo(67,82);
         art.graphics.curveTo(96,82,98,107);
         art.graphics.lineTo(10,107);
         art.graphics.endFill();
         art.graphics.moveTo(26,97);
         art.graphics.lineTo(24,107);
         art.graphics.moveTo(82,97);
         art.graphics.lineTo(84,107);
         this.fit(this.m_playerFace,art,10,6,88,86);

         var foliage:Sprite = new Sprite();
         art.addChild(foliage);
         for(var corner:int=0;corner<4;corner++)
         {
            var right:Boolean = corner%2==1;
            var bottom:Boolean = corner>=2;
            var leaves:Sprite = new Sprite();
            leaves.x=right?103:5;
            leaves.y=bottom?102:5;
            leaves.scaleX=right?-1:1;
            leaves.scaleY=bottom?-1:1;
            foliage.addChild(leaves);
            leaves.graphics.lineStyle(1.3,0x365516);
            leaves.graphics.beginFill(0x8DC43C);
            leaves.graphics.moveTo(0,0);
            leaves.graphics.curveTo(9,-2,16,7);
            leaves.graphics.curveTo(7,11,0,0);
            leaves.graphics.endFill();
            leaves.graphics.beginFill(0x659C2B);
            leaves.graphics.moveTo(0,0);
            leaves.graphics.curveTo(10,7,6,16);
            leaves.graphics.curveTo(-2,12,0,0);
            leaves.graphics.endFill();
         }
      }

      private function createHud() : void
      {
         this.m_hud=new Sprite();this.m_hud.mouseEnabled=false;this.m_hud.mouseChildren=false;
         GameComponents.instance.getComponent("GameScreen").addChild(this.m_hud);
         this.m_playerUIMovieClip.visible=false;
         var sidebarLeft:Number = 730;
         this.plate(sidebarLeft,5,120,470,true);
         var titles:Array=["Wave","Time","Points","High Combo"];
         var pauseRight:Number = 8 + 88;
         var cardWidth:Number = 122;
         var cardGap:Number = 8;
         var rowWidth:Number = titles.length * cardWidth + (titles.length - 1) * cardGap;
         var rowLeft:Number = pauseRight + (sidebarLeft - pauseRight - rowWidth) / 2;
         for(var i:int=0;i<4;i++)
         {
            var counter:Sprite=this.plate(rowLeft+i*(cardWidth+cardGap),5,cardWidth,49);
            this.statusIcon(counter,i);
            this.label(counter,titles[i],25,1,95,14);
            this.m_statValues.push(this.label(counter,"0",25,20,95,20));
         }
         this.createPortrait();
         this.plate(736,128,108,57);this.label(this.m_hud,"Health",736,131,108,15);
         for(var h:int=0;h<5;h++)this.m_hearts.push(this.makeStatusIcon(0,19,739+h*20,157));
         this.plate(736,193,108,67);this.label(this.m_hud,"WETNAPS",736,197,108,15);
         for(var n:int=0;n<3;n++)this.m_napkins.push(this.makeStatusIcon(1,24,749+n*29,224));
         this.plate(736,268,108,102);this.label(this.m_hud,"MELEE",736,272,108,15);
         this.m_meleeWell=new Sprite();this.m_meleeWell.x=743;this.m_meleeWell.y=296;this.m_hud.addChild(this.m_meleeWell);this.refreshMelee();
         this.label(this.m_hud,"PROJECTILES",731,377,118,14);
         var equipment:Equipment=this.m_playerController.equipment;
         var names:Array=equipment.getSlotGroup("projectile");
         for(i=1;i<=2;i++)
         {
            var slot:Sprite=this.plate(737+(i-1)*54,401,51,61);
            slot.alpha=i<=this.m_playerController.numProjectileSlots?1:0.45;
            this.m_slots.push(slot);this.label(slot,String(i),3,0,14,13,"left");
            var id:String=equipment.getSlot(names[i-1]);
            if(id && i<=this.m_playerController.numProjectileSlots)
            {
               var item:Item=this.m_globalInventory.getItem(id);
               if(item != null)this.fit(new Assets[item.icon](),slot,5,15,41,40);
            }
         }
         this.refreshSelection();
         this.createComboBadge();
      }

      private function createComboBadge() : void
      {
         this.m_comboBadge = this.plate(8,44,120,62);
         this.m_comboBadge.visible = false;
         var icon:Sprite = makeHudSprite(3,28);
         icon.x = 8;
         icon.y = 14;
         this.m_comboBadge.addChild(icon);

         this.label(this.m_comboBadge,"COMBO",38,4,74,12);
         this.m_comboValue = this.label(this.m_comboBadge,"",38,18,74,22);

         this.m_comboBadge.graphics.lineStyle();
         this.m_comboBadge.graphics.beginFill(0x81502A);
         this.m_comboBadge.graphics.drawRoundRect(8,51,104,5,5);
         this.m_comboBadge.graphics.endFill();

         this.m_comboTimer = new Sprite();
         this.m_comboTimer.x = 8;
         this.m_comboTimer.y = 51;
         this.m_comboTimer.graphics.beginFill(0xE98D22);
         this.m_comboTimer.graphics.drawRoundRect(0,0,104,5,5);
         this.m_comboTimer.graphics.endFill();
         this.m_comboBadge.addChild(this.m_comboTimer);
      }

      private function refreshMelee() : void
      {
         if(this.m_meleeWell==null)return;
         while(this.m_meleeWell.numChildren)this.m_meleeWell.removeChildAt(0);
         var id:String=this.m_playerController.equipment.getSlot("melee");
         var item:Item=this.m_globalInventory.getItem(id);
         if(item != null)this.fit(new Assets[item.icon](),this.m_meleeWell,0,0,94,65);
      }

      private function refreshSelection() : void
      {
         for(var i:int=0;i<this.m_slots.length;i++)
         {
            var slot:Sprite=this.m_slots[i];
            var border:Sprite=slot.getChildByName("selected") as Sprite;
            if(border==null){border=new Sprite();border.name="selected";slot.addChild(border);border.graphics.lineStyle(2.5,0x874413);border.graphics.drawRoundRect(1,1,49,59,12);}
            border.visible=i+1==this.m_selectedSlot;
         }
      }

      private function setValue(index:int,value:String) : void
      {
         var field:TextField=this.m_statValues[index] as TextField;
         if(field.text != value)field.text=value;
      }

      private function onUseWetnap(param1:Event) : void
      {
         this.m_playerFace.hand.gotoAndPlay(1);
      }
   }
}

