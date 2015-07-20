/**
 * meal penalty rules form view
 * @author kshahu
 */

Ext.define('CapsPay.view.rules.mprules.MPRulesForm',{
	extend:'CapsPay.view.common.CustomForm',
	//extend:'Ext.form.Panel',
	requires:['CapsPay.view.common.CustomForm','CapsPay.view.common.CustomCombo'],
	xtype:'rules-mprulesform',
	bodyPadding:'20 0 20 0',
	autoScroll:true,
	isDuplicateBtn:true,
	layout:{
		type:'vbox',
		align:'stretch',
		pack:'start'
	},
	items:[{
	       xtype:'fieldset',
	       border:'0 0 2 0',
	       items:[{
	    		xtype:'textfield',
				fieldLabel:'Mp Name',
				width:'40%',
				labelWidth:110,
				name:'MpName'
	    	},{
	    		xtype:'customtextarea',
				fieldLabel:'Description',
				width:'40%',
				labelWidth:110,
				name:'Description'	
	    	}
	    	]
			},    
	       /*first Row*/
	       {
	    	   xtype:'container',
	    	   defaults:{
	    		   padding:'0 0 0 10'
	    		   },
	    	   layout:{
		    		type:'column',
		    		pack:'start'
		    	},
	    	   items:[
	    	          {
	    	       columnWidth:.25,
	    		   xtype:'datefield',
	    		   fieldLabel:'Effective Date',
	    		   labelWidth:110,
	    		   name:'EffectiveDate'
	    	   },{
	    		   columnWidth:.3,
	    		   xtype:'combo',
	    		   labelWidth:140,
	    		   fieldLabel:'Effective-Dated Rows',
	    		   name:'EffectiveDatedRows'
	    	   },
	    	   {
	    		   columnWidth:.2,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   labelWidth:70,
	    		   fieldLabel:'MP Buyout',
	    		   name:'MPBuyout'
	    	   }
	    	     ]
	       },
	       /*end of first Row*/
	       
	       /*second Row*/
	       
	       {
	    	   xtype:'container',
	    	   defaults:{
	    		   padding:'5 0 0 10',
	    		   labelAlign:'top',
	    		   labelSeparator:'',
	    		   },
	    	   layout:{
		    		type:'column',
		    		pack:'start'
		    	},
	    	   items:[
	    	          {
	    	       columnWidth:.12,
	    		   xtype:'numberfield',
	    		   allowDecimals:false,
	    		   hideTrigger:true,
	    		   fieldLabel:'Min Meal <br>Length(Mins)',
	    		   labelWidth:110,
	    		   name:'MinMealLength'
	    	   },
	    	   {
	    		   columnWidth:.12,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   allowDecimals:false,
	    		   fieldLabel:'Max Meal <br>Length(Mins)',
	    		   labelWidth:110,
	    		   name:'MaxMealLength'
	    	   },
	    	   {   columnWidth:.20,
	    		   xtype:'fieldcontainer',
	    		   labelWidth:150,
	    		   labelAlign:'top',
	    		   fieldLabel:'Only 1 Meal Within(Hours)',
	    		   layout:'hbox',
	    		   items:[
	    		          {
	    		        	  xtype:'customcombo',
	    		        	  width:50,
	    		        	  bind:{store:'{only1MealList}'},
	    		        	  name:'MealType'
	    		          },
	    		          {
	    		        	  xtype:'numberfield',
	    		        	  //width:70,
	    		        	  flex:1,
	    		        	  padding:'0 0 0 5',
	    		        	  hideTrigger:true,
	    		        	  name:'MealWithinHrs'
	    		          }
	    		   ]
	    	   },
	    	   {
	    		   columnWidth:.12,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   labelWidth:140,
	    		   fieldLabel:'Last Meal Total <br>Work Minimum(Hrs)',
	    		   name:'LastMealTotalWorkMinimumHrs'
	    	   },
	    	   {   columnWidth:.12,
	    		   xtype:'checkbox',
	    		   labelWidth:150,
	    		   fieldLabel:'Meal 2 Same <br>As Meal 1',
	    		   name:'Meal2SameAsMeal1'
	    	   },
	    	   {
	    		   columnWidth:.12,
	    		   xtype:'numberfield',
	    		   allowDecimals:false,
	    		   hideTrigger:true,
	    		   labelWidth:150,
	    		   fieldLabel:'Max Meals with <br>Penalties',
	    		   name:'MaxMealswithPenalties'
	    	   }
	    	   ]
	       },
	       
	       /*end of second Row*/
	       
	       /*third Row*/
	       
	       {
	    	   xtype:'container',
	    	   defaults:{
	    		   padding:'5 0 0 10',
	    		   labelAlign:'top',
	    		   labelSeparator:'',
	    		   labelWidth:100
	    		   },
	    	   layout:{
		    		type:'column',
		    		pack:'start'
		    	},
	    	   items:[
	    	          {
	    	       columnWidth:.1,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   allowDecimals:false,
	    		   fieldLabel:'Grace Period <br>(Mins)',
	    		   labelWidth:110,
	    		   name:'GracePeriod'
	    	   },{
	    		   columnWidth:.06,
	    		   xtype:'checkbox',
	    		   //labelWidth:100,
	    		   fieldLabel:'Grace 2<br>Diff',
	    		   name:'Grace2Diff'
	    	   },
	    	  
	    	   {
	    		   columnWidth:.1,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   allowDecimals:false,
	    		   //labelWidth:100,
	    		   fieldLabel:'Wrap Grace <br>Period(Mins)',
	    		   name:'WrapGracePeriod'
	    	   },
	    	   {
	    		   columnWidth:.1,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   allowDecimals:false,
	    		   //labelWidth:100,
	    		   fieldLabel:'First or Only <br>Interval(Mins)',
	    		   name:'FirstOrOnlyInterval'
	    	   },
	    	   {
	    		   columnWidth:.1,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   allowDecimals:false,
	    		   //labelWidth:100,
	    		   fieldLabel:'Subsequent <br>Interval (Mins)',
	    		   name:'SubsequentIntervalMins'
	    	   }
	    	   ,{
	    		   columnWidth:.1,
	    		   xtype:'checkbox',
	    		   //labelWidth:100,
	    		   fieldLabel:'Allow French <br>Hours',
	    		   name:'AllowFrenchHours'
	    	   },
	    	  
	    	   {
	    		   columnWidth:.1,
	    		   xtype:'checkbox',
	    		   //labelWidth:100,
	    		   fieldLabel:'Meal Nd In <br>Gold Time',
	    		   name:'MealNdInGoldTime'
	    	   },
	    	   {
	    		   columnWidth:.05,
	    		   xtype:'checkbox',
	    		   labelWidth:40,
	    		   fieldLabel:'Meals Nd',
	    		   name:'MealsNd'
	    	   },
	    	   {
	    		   columnWidth:.1,
	    		   xtype:'checkbox',
	    		   labelWidth:120,
	    		   fieldLabel:'Subtract Meal In <br>Gold Time',
	    		   name:'SubtractMealInGoldTime'
	    	   }
	    	          ]
	       },
	       
	       /*end of third Row*/
	       
	       /* forth Row*/
	       {
	    	   xtype:'container',
	    	   defaults:{
	    		   padding:'5 0 0 10',
	    		   labelAlign:'top',
	    		   labelSeparator:'',
	    		   labelWidth:100
	    		   },
	    	   layout:{
		    		type:'column',
		    		pack:'start'
		    	},
	    	   items:[
	    	          {
	    	       columnWidth:.1,
	    		   xtype:'checkbox',
	    		   fieldLabel:'Last Meal<br> Walking Allowed',
	    		   labelWidth:110,
	    		   name:'LastMealWalkingAllowed'
	    	   },{
	    		   columnWidth:.15,
	    		   xtype:'numberfield',
	    		   allowDecimals:false,
	    		   hideTrigger:true,
	    		   maxLength:3,
	    		   fieldLabel:'Last Meal Walking <br>Grace Period (Mins)',
	    		   name:'LastMealWalkingGracePeriodMins'
	    	   },
	    	  
	    	   {
	    		   columnWidth:.1,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   fieldLabel:'NDB Cut-off <br>Interval (Hours)',
	    		   name:'WrapGracePeriod'
	    	   },
	    	   {
	    		   columnWidth:.1,
	    		   xtype:'checkbox',
	    		   fieldLabel:'Portal to <br>Portal',
	    		   name:'PortaltoPortal'
	    	   },
	    	   {
	    		   columnWidth:.1,
	    		   xtype:'checkbox',
	    		   fieldLabel:'Include <br>Travel AM',
	    		   name:'IncludeTravelAM'
	    	   }
	    	   ,{
	    		   columnWidth:.1,
	    		   xtype:'checkbox',
	    		   fieldLabel:'Include <br>Travel PM',
	    		   name:'IncludeTravelPM'
	    	   },
	    	  
	    	   {   
	    		   columnWidth:.1,
	    		   xtype:'checkbox',
	    		   fieldLabel:'Include <br>Makeup AM',
	    		   name:'IncludeMakeupAM'
	    	   },
	    	   {
	    		   columnWidth:.1,
	    		   xtype:'checkbox',
	    		   fieldLabel:'Include <br>Makeup PM',
	    		   name:'IncludeMakeupPM'
	    	   }
	    	          ]
	       },
	       /* end of forth Row*/
	       
	       /*fifth Row*/
	       {
	    	   xtype:'container',
	    	   defaults:{
	    		   padding:'5 0 0 5',
	    		   labelSeparator:''
	    		   },
	    	   layout:{
		    		type:'column',
		    		pack:'start'
		    	},
	    	   items:[
	    	   {
	    		   xtype:'displayfield',
	    		   fieldLabel:'Meal',
	    		   labelStyle:'visibility:hidden',
	    		   labelWidth:40
	    	   },
	    	   {
	    	       columnWidth:.05,
	    		   xtype:'label',
	    		   html:'Elapsed Min<br>(Hours)'
	    	   },
	    	   {
	    		   columnWidth:.05,
	    		   xtype:'label',
	    		   html:'Elapsed Max<br>(Hours)'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'label',
	    	       html:'<br><br>Intervals'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'label',
	    	       padding:'5 0 0 15',
	    	       html:'<br><br>Interval 1'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'label',
	    	       html:'<br><br>Flat'
	    	   },
	    	   {
	    	       columnWidth:.02,
	    	       xtype:'label',
	    	       html:'<br><br>Hr'
	    	   },
	    	   {
	    		   columnWidth:.07,
	    	       xtype:'label',
	    	       padding:'5 0 0 15',
	    	       html:'<br><br>Interval 2'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'label',
	    	       html:'<br><br>Flat'
	    	   },
	    	   {
	    	       columnWidth:.02,
	    	       xtype:'label',
	    	       html:'<br><br>Hr'
	    	   },
	    	   {
	    		   columnWidth:.07,
	    	       xtype:'label',
	    	       padding:'5 0 0 15',
	    	       html:'<br><br>Interval 3'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'label',
	    	       html:'<br><br>Flat'
	    	   },
	    	   {
	    	       columnWidth:.02,
	    	       xtype:'label',
	    	       html:'<br><br>Hr'
	    	   },
	    	   {
	    		   columnWidth:.07,
	    	       xtype:'label',
	    	       padding:'5 0 0 15',
	    	       html:'<br><br>Interval 4'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'label',
	    	       html:'<br><br>Flat'
	    	   },
	    	   {
	    	       columnWidth:.02,
	    	       xtype:'label',
	    	       html:'<br><br>Hr'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'label',
	    	       padding:'5 0 0 15',
	    	       html:'<br><br>Interval 5'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'label',
	    	       html:'<br><br>Flat'
	    	   },
	    	   {
	    	       columnWidth:.02,
	    	       xtype:'label',
	    	       html:'<br><br>Hr'
	    	   },
	    	   {
	    		   columnWidth:.10,
	    		   xtype:'label',
	    		   padding:'5 0 0 15',
	    		   html:'<br>Interval X<br>Max'
	    	   }
	    	     ]
	       },
	       /*end of  fifth Row*/
	       
	       /*six Row*/
	       
	       {
	    	   xtype:'container',
	    	   defaults:{
	    		   padding:'5 0 0 5',
	    		   labelSeparator:''
	    		   },
	    	   layout:{
		    		type:'column',
		    		pack:'start'
		    	},
	    	   items:[
	    	    {
	    		   xtype:'displayfield',
	    		   fieldLabel:'Meal 1',
	    		   labelWidth:40
	    	   },
	    	   {
	    	       columnWidth:.05,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   maxLength:8,
	    		   value:'0.00'
	    	   },
	    	   {
	    		   columnWidth:.05,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   maxLength:8,
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       maxLength:3,
	    	       minValue:0,
	    	       allowDecimals:false,
	    		   value:'0'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'customcombo',
	    	       bind:{store:'{intervalsList}'},
	    	       padding:'5 0 0 15',
	    	       name:''
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       maxLength:9
	    	   },
	    	   {
	    	       columnWidth:.02,
	    	       xtype:'checkbox'
	    	   },
	    	   {
	    		   columnWidth:.07,
	    	       xtype:'customcombo',
	    	       bind:{store:'{intervalsList}'},
	    	       padding:'5 0 0 15',
	    	       name:''
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       maxLength:9
	    	   },
	    	   {
	    	       columnWidth:.02,
	    	       xtype:'checkbox'
	    	   },
	    	   {
	    		   columnWidth:.07,
	    	       xtype:'customcombo',
	    	       bind:{store:'{intervalsList}'},
	    	       padding:'5 0 0 15',
	    	       name:''
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       maxLength:9
	    	   },
	    	   {
	    	       columnWidth:.02,
	    	       xtype:'checkbox'
	    	   },
	    	   {
	    		   columnWidth:.07,
	    	       xtype:'customcombo',
	    	       bind:{store:'{intervalsList}'},
	    	       padding:'5 0 0 15',
	    	       name:''
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       maxLength:9
	    	   },
	    	   {
	    	       columnWidth:.02,
	    	       xtype:'checkbox'
	    	   },
	    	   {
	    		   columnWidth:.07,
	    	       xtype:'customcombo',
	    	       bind:{store:'{intervalsList}'},
	    	       padding:'5 0 0 15',
	    	       name:''
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       maxLength:9
	    	   },
	    	   {
	    	       columnWidth:.02,
	    	       xtype:'checkbox'
	    	   },
	    	   {
	    		   columnWidth:.07,
	    		   xtype:'numberfield',
	    		   maxLength:3,
	    		   hideTrigger:true,
	    		   padding:'5 0 0 15',
	    		   minValue:0,
	    		   value:0
	    	   }
	    	     ]
	       },
	       /*end of six Row*/
	       
	       /*seven row*/
	       {
	    	   xtype:'container',
	    	   defaults:{
	    		   padding:'5 0 0 5',
	    		   labelSeparator:''
	    		   },
	    	   layout:{
		    		type:'column',
		    		pack:'start'
		    	},
	    	   items:[
	    	    {
	    		   xtype:'displayfield',
	    		   fieldLabel:'Meal 2',
	    		   labelWidth:40
	    	   },
	    	   {
	    	       columnWidth:.05,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   maxLength:8,
	    		   value:'0.00'
	    	   },
	    	   {
	    		   columnWidth:.05,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   maxLength:8,
	    		  // padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       maxLength:3,
	    	       minValue:0,
	    	       allowDecimals:false,
	    		   value:'0'
	    	   },
	    	   {
	    		   columnWidth:.07,
	    	       xtype:'customcombo',
	    	       bind:{store:'{intervalsList}'},
	    	       padding:'5 0 0 15',
	    	       name:''
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       maxLength:9
	    	   },
	    	   {
	    	       columnWidth:.02,
	    	       xtype:'checkbox'
	    	   },
	    	   {
	    		   columnWidth:.07,
	    	       xtype:'customcombo',
	    	       bind:{store:'{intervalsList}'},
	    	       padding:'5 0 0 15',
	    	       name:''
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       maxLength:9
	    	   },
	    	   {
	    	       columnWidth:.02,
	    	       xtype:'checkbox'
	    	   },
	    	   {
	    		   columnWidth:.07,
	    	       xtype:'customcombo',
	    	       bind:{store:'{intervalsList}'},
	    	       padding:'5 0 0 15',
	    	       name:''
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       maxLength:9
	    	   },
	    	   {
	    	       columnWidth:.02,
	    	       xtype:'checkbox'
	    	   },
	    	   {
	    		   columnWidth:.07,
	    	       xtype:'customcombo',
	    	       bind:{store:'{intervalsList}'},
	    	       padding:'5 0 0 15',
	    	       name:''
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       maxLength:9
	    	   },
	    	   {
	    	       columnWidth:.02,
	    	       xtype:'checkbox'
	    	   },
	    	   {
	    		   columnWidth:.07,
	    	       xtype:'customcombo',
	    	       bind:{store:'{intervalsList}'},
	    	       padding:'5 0 0 15',
	    	       name:''
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       maxLength:9
	    	   },
	    	   {
	    	       columnWidth:.02,
	    	       xtype:'checkbox'
	    	   },
	    	   {
	    		   columnWidth:.07,
	    		   xtype:'numberfield',
	    		   maxLength:3,
	    		   hideTrigger:true,
	    		   padding:'5 0 0 15',
	    		   minValue:0,
	    		   value:0
	    	   }
	    	     ]
	       },
	       
	       /*end of seven row*/
	       
	       /*eight row*/
	       {
	    	   xtype:'container',
	    	   defaults:{
	    		   padding:'5 0 0 5',
	    		   labelSeparator:''
	    		   },
	    	   layout:{
		    		type:'column',
		    		pack:'start'
		    	},
	    	   items:[
	    	      {
	    		   xtype:'displayfield',
	    		   fieldLabel:'Meal 3',
	    		   labelWidth:40
	    	   },
	    	   {
	    	       columnWidth:.05,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   maxLength:8,
	    		  // padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    		   columnWidth:.05,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   maxLength:8,
	    		  // padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       maxLength:3,
	    	       minValue:0,
	    	       allowDecimals:false,
	    		   value:'0'
	    	   },
	    	   {
	    		   columnWidth:.07,
	    	       xtype:'customcombo',
	    	       bind:{store:'{intervalsList}'},
	    	       padding:'5 0 0 15',
	    	       name:''
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       maxLength:9
	    	   },
	    	   {
	    	       columnWidth:.02,
	    	       xtype:'checkbox'
	    	   },
	    	   {
	    		   columnWidth:.07,
	    	       xtype:'customcombo',
	    	       bind:{store:'{intervalsList}'},
	    	       padding:'5 0 0 15',
	    	       name:''
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       maxLength:9
	    	   },
	    	   {
	    	       columnWidth:.02,
	    	       xtype:'checkbox'
	    	   },
	    	   {
	    		   columnWidth:.07,
	    	       xtype:'customcombo',
	    	       bind:{store:'{intervalsList}'},
	    	       padding:'5 0 0 15',
	    	       name:''
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       maxLength:9
	    	   },
	    	   {
	    	       columnWidth:.02,
	    	       xtype:'checkbox'
	    	   },
	    	   {
	    		   columnWidth:.07,
	    	       xtype:'customcombo',
	    	       bind:{store:'{intervalsList}'},
	    	       padding:'5 0 0 15',
	    	       name:''
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       maxLength:9
	    	   },
	    	   {
	    	       columnWidth:.02,
	    	       xtype:'checkbox'
	    	   },
	    	   {
	    		   columnWidth:.07,
	    	       xtype:'customcombo',
	    	       bind:{store:'{intervalsList}'},
	    	       padding:'5 0 0 15',
	    	       name:''
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       maxLength:9
	    	   },
	    	   {
	    	       columnWidth:.02,
	    	       xtype:'checkbox'
	    	   },
	    	   {
	    		   columnWidth:.07,
	    		   xtype:'numberfield',
	    		   maxLength:3,
	    		   hideTrigger:true,
	    		   padding:'5 0 0 15',
	    		   minValue:0,
	    		   value:0
	    	   }
	    	     ]
	       },
	       /*end of eight row*/
	       {
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				// anchor : '80%',
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Last updated By'
				}, {
					xtype : 'tbspacer',
					width : 5
				}, {
					xtype : 'displayfield',
					name : 'updateUser'
				}, {
					xtype : 'tbspacer',
					width : 50
				}, {
					xtype : 'label',
					text : ' @ '
				}, {
					xtype : 'tbspacer',
					width : 5
				}, {
					xtype : 'displayfield',
					fieldLabel : '',
					name : 'updateDatetime'
				} ]
			}
	       ]
});