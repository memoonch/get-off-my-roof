package com.getoffmyroof.screens
{
   import com.getoffmyroof.assets.Assets;
   import com.getoffmyroof.controllers.PlayerController;
   import com.getoffmyroof.engine.GameComponents;
   import com.getoffmyroof.inventory.Equipment;
   import com.getoffmyroof.inventory.EquipmentSlotGroups;
   import com.getoffmyroof.inventory.Inventory;
   import com.getoffmyroof.inventory.Item;
   import com.getoffmyroof.save.SaveLoadManager;
   import com.getoffmyroof.ui.ItemBox;
   import com.whatthefawk.audio.AudioManager;
   import com.whatthefawk.screens.AScreen;
   import com.whatthefawk.screens.IScreenItem;
   import com.whatthefawk.screens.ScreenManager;
   import com.whatthefawk.ui.DropEvent;
   import com.whatthefawk.ui.Scrollbar;
   import com.whatthefawk.utils.SpriteUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.utils.getDefinitionByName;
   
   import flash.text.TextFormat;
   import flash.text.TextField;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import com.getoffmyroof.ui.GameButton;
   [Embed(source="/_assets/assets.swf", symbol="symbol677")]
   public class PlayerSetupScreen extends AScreen
   {
      
      public var btn_main_menu:btn_main_menu_class;
      
      public var inventory_scrollbar:Scrollbar;
      
      private var m_audioManager:AudioManager;
      
      private var mc_playerEquipment:*;
      
      private var mc_inventoryContent:Sprite;
      
      private var m_screenManager:ScreenManager;
      
      public var inventory_area:MovieClip;
      
      public var inventory_content:MovieClip;
      
      private var m_saveLoadManager:SaveLoadManager;
      
      private var m_globalInventory:Inventory;
      
      public var inventory_mask:MovieClip;
      
      public var player_equipment:MovieClip;
      
      private var mc_inventoryScrollbar:Scrollbar;
      
      private var m_playerController:PlayerController;
      
      public function PlayerSetupScreen(param1:IScreenItem = null)
      {
         super(param1);
         this.m_audioManager = GameComponents.instance.getAudioManager();
         this.m_screenManager = GameComponents.instance.getScreenManager();
         this.m_playerController = GameComponents.instance.getComponent("PlayerController");
         this.m_globalInventory = GameComponents.instance.getComponent("GlobalInventory");
         this.m_saveLoadManager = GameComponents.instance.getComponent("SaveLoadManager");
         if(!this.m_audioManager.isPlaying("MenuMusic"))
         {
            this.m_audioManager.play("MenuMusic",100,1,0,"MenuMusic");
         }
         stop();
         for(var i:int=0;i<numChildren;i++)getChildAt(i).visible=false;
         redraw();
      }
      private function pauseText(parent:Sprite,value:String,px:Number,py:Number,w:Number,size:int) : void
      {
         var text:TextField=new TextField();text.defaultTextFormat=new TextFormat("Roof HUD",size,0x3C210E,true,null,null,null,null,"center");
         text.embedFonts=true;text.antiAliasType="advanced";text.gridFitType="pixel";text.x=px;text.y=py;text.width=w;text.height=size+12;text.text=value;text.selectable=false;text.mouseEnabled=false;parent.addChild(text);
      }

      private function pausePlate(panel:Sprite,w:Number,h:Number,wood:Boolean=false,state:int=0) : void
      {
         var matrix:Matrix=new Matrix();matrix.createGradientBox(w,h,Math.PI/2);
         panel.graphics.clear();panel.graphics.lineStyle(2.5,0x653713);
         panel.graphics.beginGradientFill("linear",state==2?[0xE8AD47,0xF4C975]:state==1?[0xFFF6BD,0xF9C548]:wood?[0xEEA64F,0xBE712B]:[0xFFF1D4,0xF6D29A],[1,1],[0,255],matrix);
         panel.graphics.drawRoundRect(0,0,w,h,22);panel.graphics.endFill();
      }

      private var shopSkin:Sprite;
      private var preview:Sprite;
      private var chosen:Item;
      private var category:String="all";
      private var page:int=0;
      private var filtered:Array=[];
      private function shopButton(parent:Sprite,title:String,px:Number,py:Number,w:Number,h:Number,handler:Function) : GameButton {
         var button:GameButton=new GameButton();button.x=px;button.y=py;this.pausePlate(button,w,h);this.pauseText(button,title,0,3,w,17);parent.addChild(button);if(handler!=null)button.addEventListener(MouseEvent.CLICK,handler);return button;
      }
      private function shopIcon(parent:Sprite,item:Item,px:Number,py:Number,w:Number,h:Number) : void {
         if(!Assets[item.icon])return;var icon:Sprite=new Assets[item.icon]();var bounds:Rectangle=icon.getBounds(icon);var scale:Number=Math.min(w/Math.max(1,bounds.width),h/Math.max(1,bounds.height));icon.scaleX=icon.scaleY=scale;icon.x=px+(w-bounds.width*scale)/2-bounds.x*scale;icon.y=py+(h-bounds.height*scale)/2-bounds.y*scale;icon.mouseEnabled=false;parent.addChild(icon);
      }

      private var layer:Sprite;
      private var activeSlot:String="melee";
      private var page:int=0;

      private function redraw() : void
      {
         if(layer!=null)removeChild(layer);
         layer=new Sprite();
         addChild(layer);
         var yard:Sprite=new fog.as3.FogDevPreloader_LogoStill();
         yard.width=853.333333;
         yard.height=480;
         yard.mouseEnabled=false;
         layer.addChild(yard);

         var board:Sprite=new Sprite();
         board.x=70;
         board.y=26;
         pausePlate(board,714,407,true);
         layer.addChild(board);
         pauseText(board,"LOADOUT BENCH",16,8,682,27);

         var equipment:Equipment=m_playerController.equipment;
         var slots:Array=equipment.getSlotGroup(EquipmentSlotGroups.PROJECTILE);
         var count:int=Math.min(slots.length,m_playerController.numProjectileSlots);
         drawSlot(board,"Melee","melee",23);
         for(var i:int=0;i<Math.min(2,count);i++)
            drawSlot(board,"Projectile "+(i+1),String(slots[i]),248+225*i);

         var options:Array=[];
         var projectile:Boolean=activeSlot!="melee";
         if(projectile)options.push(null);
         for each(var item:Item in m_playerController.inventory.items)
            if(item.type==(projectile?"projectile":"melee"))options.push(item);
         if(options.length==0)pauseText(board,"No owned weapons for this slot",23,231,668,18);
         else pauseText(board,"Choose a weapon for "+(projectile?"Projectile "+(slots.indexOf(activeSlot)+1):"Melee"),23,196,668,18);
         var current:String=equipment.getSlot(activeSlot);
         for(i=0;i<5 && page*5+i<options.length;i++)
         {
            item=options[page*5+i] as Item;
            var card:GameButton=shopButton(board,item?item.name:"Empty Slot",23+i*135,232,128,104,chooseWeapon(item));
            if((item && item.id==current) || (!item && !current))
            {
               pausePlate(card,128,104,false,1);
               pauseText(card,"SELECTED",0,80,128,12);
            }
            if(item)shopIcon(card,item,8,28,112,50);
         }
         if(page>0)shopButton(board,"<",23,344,54,28,changePage(-1));
         if((page+1)*5<options.length)shopButton(board,">",637,344,54,28,changePage(1));
         shopButton(board,"Main Menu",132,365,211,30,onMainMenuClick);
         shopButton(board,"Tool Shed",371,365,211,30,function(e:Event):void{m_screenManager.setScreen("ItemShopScreen");});
      }

      private function drawSlot(board:Sprite,title:String,slot:String,px:Number) : void
      {
         var id:String=m_playerController.equipment.getSlot(slot);
         var item:Item=id?m_globalInventory.getItem(id):null;
         var well:GameButton=shopButton(board,title,px,53,218,132,chooseSlot(slot));
         if(slot==activeSlot)
         {
            pausePlate(well,218,132,false,1);
            well.graphics.lineStyle(2,0xAA6B14);
            well.graphics.drawRoundRect(3,3,212,126,16);
         }
         if(item)shopIcon(well,item,15,28,188,73);
         pauseText(well,item?item.name:"Empty",0,104,218,15);
      }

      private function chooseSlot(slot:String) : Function
      {
         return function(e:Event):void{activeSlot=slot;page=0;redraw();};
      }

      private function changePage(delta:int) : Function
      {
         return function(e:Event):void{page+=delta;redraw();};
      }

      private function chooseWeapon(item:Item) : Function
      {
         return function(e:Event):void{
            var equipment:Equipment=m_playerController.equipment;
            if(item)
            {
               equipment.unequipItem(item.id);
               equipment.equip(item.id,activeSlot);
            }
            else equipment.unequip(activeSlot);
            saveLoadout();
            redraw();
         };
      }

      private function saveLoadout() : void {m_saveLoadManager.save("local",m_playerController.getValueObject());}
      private function onMainMenuClick(e:Event) : void {saveLoadout();m_screenManager.setScreen("MainScreen");}
   }
}
