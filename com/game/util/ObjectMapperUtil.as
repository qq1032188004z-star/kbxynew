package com.game.util
{
   import flash.utils.describeType;
   import flash.utils.getDefinitionByName;
   import flash.utils.getQualifiedClassName;
   
   public class ObjectMapperUtil
   {
      
      public function ObjectMapperUtil()
      {
         super();
      }
      
      public static function map(source:Object, target:Object, deep:Boolean = true, ignoreKeys:Array = null) : void
      {
         var typeDesc:XML;
         var ignoreMap:Object;
         var key:String = null;
         var k:String = null;
         var varInfo:XMLList = null;
         var accInfo:XMLList = null;
         var propType:String = null;
         var srcValue:* = undefined;
         var targetValue:* = undefined;
         if(!source || !target)
         {
            return;
         }
         typeDesc = describeType(target);
         ignoreMap = {};
         if(Boolean(ignoreKeys))
         {
            for each(k in ignoreKeys)
            {
               ignoreMap[k] = true;
            }
         }
         for(key in source)
         {
            if(!Boolean(ignoreMap[key]))
            {
               varInfo = typeDesc.variable.(@name == key);
               accInfo = typeDesc.accessor.(@name == key);
               propType = "";
               if(varInfo.length() > 0)
               {
                  propType = varInfo.@type;
               }
               else
               {
                  if(accInfo.length() <= 0)
                  {
                     continue;
                  }
                  propType = accInfo.@type;
               }
               srcValue = source[key];
               targetValue = target[key];
               try
               {
                  if(deep && srcValue is Object && !(srcValue is Array) && targetValue != null)
                  {
                     map(srcValue,targetValue,deep,ignoreKeys);
                  }
                  else if(srcValue is Array && propType == "Array")
                  {
                     target[key] = cloneArray(srcValue,deep);
                  }
                  else
                  {
                     target[key] = convertType(srcValue,propType);
                  }
               }
               catch(e:Error)
               {
                  trace("[ObjectMapper] 无法赋值属性：" + key + " → " + e.message);
                  continue;
               }
            }
         }
      }
      
      public static function mapObject(source:Object, target:Object = null) : Object
      {
         var key:String = null;
         if(target == null)
         {
            target = {};
         }
         for(key in source)
         {
            target[key] = source[key];
         }
         return target;
      }
      
      public static function clone(source:Object, deep:Boolean = true) : *
      {
         var className:String;
         var copy:*;
         var typeDesc:XML;
         var cls:Class = null;
         var v:XML = null;
         var a:XML = null;
         var key:String = null;
         var value:* = undefined;
         var name:String = null;
         var val:* = undefined;
         if(source == null)
         {
            return null;
         }
         if(!(source is Object) || source is Function)
         {
            return source;
         }
         if(source is Array)
         {
            return cloneArray(source as Array,deep);
         }
         className = getQualifiedClassName(source);
         try
         {
            cls = getDefinitionByName(className) as Class;
         }
         catch(e:Error)
         {
            cls = Object;
         }
         copy = new cls();
         typeDesc = describeType(source);
         for each(v in typeDesc.variable)
         {
            key = v.@name;
            value = source[key];
            copy[key] = deep ? clone(value,true) : value;
         }
         for each(a in typeDesc.accessor)
         {
            if(a.@access == "readwrite" || a.@access == "writeonly")
            {
               name = a.@name;
               try
               {
                  val = source[name];
                  copy[name] = deep ? clone(val,true) : val;
               }
               catch(e:Error)
               {
               }
            }
         }
         return copy;
      }
      
      private static function cloneArray(arr:Array, deep:Boolean = true) : Array
      {
         var item:* = undefined;
         var newArr:Array = [];
         for each(item in arr)
         {
            if(deep && item is Object && !(item is Function))
            {
               newArr.push(clone(item,true));
            }
            else
            {
               newArr.push(item);
            }
         }
         return newArr;
      }
      
      private static function convertType(value:*, targetType:String) : *
      {
         var cls:Class = null;
         var obj:* = undefined;
         if(value == null)
         {
            return null;
         }
         switch(targetType)
         {
            case "int":
            case "uint":
               return int(value);
            case "Number":
               return Number(value);
            case "Boolean":
               if(value is String)
               {
                  return value == "true" || value == "1";
               }
               return Boolean(value);
               break;
            case "String":
               return String(value);
            case "Array":
               return value is Array ? value : [value];
            default:
               try
               {
                  cls = getDefinitionByName(targetType) as Class;
                  if(value is Object)
                  {
                     obj = new cls();
                     map(value,obj);
                     return obj;
                  }
               }
               catch(e:Error)
               {
               }
               return value;
         }
      }
   }
}

