/**
 * overtime rules form
 * @author kshahu
 */

Ext.define('CapsPay.view.rules.overtime.otrules.OTRulesForm',{
	extend:'CapsPay.view.common.CustomForm',
	//extend:'Ext.form.Panel',
	requires:['CapsPay.view.common.CustomForm'],
	xtype:'otrulesform',
	bodyPadding:'20 0 20 0',
	autoScroll:true,
	layout:{
		type:'vbox',
		align:'stretch',
		pack:'start'
	},
	items:[{
	       xtype:'fieldset',
	       border:'0 0 2 0',
	       layout:{type:'column'},
	       items:[
	       {
	    	columnWidth:.5,
	    	xtype:'container',
	    	layout:{
	    		type:'vbox',
	    		align:'stretch',
	    		pack:'start'
	    	},
	    	items:[{
	    		xtype:'customtextfield',
				fieldLabel:'Rule Name',
				 labelWidth:110,
				name:'RuleName'
	    	},{
	    		xtype:'customtextarea',
				fieldLabel:'Description',
				labelWidth:110,
				name:'Description'	
	    	}
	    	]
			
	       },
	       {    columnWidth:.5,
	    	   xtype:'container',
	    	   margin:'0 0 0 20',
	    	   layout:{
		    		type:'vbox',
		    		align:'stretch',
		    		pack:'start'
		    	},
		    	items:[{
		    		xtype:'checkbox',
					fieldLabel:'Active',
					name:'Active'
		    	},{
		    		xtype:'checkbox',
					fieldLabel:'Generic Rule',
					name:'Standard'	
		    	}
		    	]
		   }]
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
	    	   {   columnWidth:.1,
	    		   xtype:'label',
	    		   labelWidth:100,
	    		   text:'Default Grid'
	    	   },
	    	   {
	    		   columnWidth:.1,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   labelWidth:20,
	    		   labelSeparator:'',
	    		   fieldLabel:'100',
	    		   name:'100'
	    	   },
	    	   {
	    		   columnWidth:.1,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   labelWidth:20,
	    		   labelSeparator:'',
	    		   fieldLabel:'150',
	    		   name:'150'
	    	   },
	    	   {
	    		   columnWidth:.1,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   labelWidth:20,
	    		   labelSeparator:'',
	    		   fieldLabel:'200',
	    		   name:'200'
	    	   }
	    	          ]
	       },
	       /*end of first Row*/
	       
	       /*second Row*/
	       
	       {
	    	   xtype:'container',
	    	   defaults:{
	    		   padding:'5 0 0 10'
	    		   },
	    	   layout:{
		    		type:'column',
		    		pack:'start'
		    	},
	    	   items:[
	    	          {
	    	       columnWidth:.25,
	    		   xtype:'combo',
	    		   fieldLabel:'Rule Calc Method',
	    		   labelWidth:110,
	    		   name:'RuleCalcMethod'
	    	   },{
	    		   columnWidth:.20,
	    		   xtype:'customtextfield',
	    		   labelWidth:140,
	    		   fieldLabel:'Week OT after',
	    		   name:'WeekOTafter'
	    	   },
	    	   {   columnWidth:.22,
	    		   xtype:'combo',
	    		   labelWidth:150,
	    		   fieldLabel:'Week-total Calc Method',
	    		   name:'WeektotalCalcMethod'
	    	   },
	    	   {
	    		   columnWidth:.22,
	    		   xtype:'combo',
	    		   labelWidth:150,
	    		   fieldLabel:'Days to Count for Work',
	    		   name:'DaystoCountforWork'
	    	   }
	    	   ]
	       },
	       
	       /*end of second Row*/
	       
	       /*third Row*/
	       
	       {
	    	   xtype:'container',
	    	   defaults:{
	    		   padding:'5 0 0 10'
	    		   },
	    	   layout:{
		    		type:'column',
		    		pack:'start'
		    	},
	    	   items:[
	    	          {
	    	       columnWidth:.25,
	    		   xtype:'combo',
	    		   fieldLabel:'Long Day Rule',
	    		   labelWidth:110,
	    		   name:'LongDayRule'
	    	   },{
	    		   columnWidth:.12,
	    		   xtype:'checkbox',
	    		   labelWidth:100,
	    		   fieldLabel:'OT on Elapsed',
	    		   name:'OTOnElapsed'
	    	   },
	    	  
	    	   {
	    		   columnWidth:.13,
	    		   xtype:'checkbox',
	    		   labelWidth:100,
	    		   fieldLabel:'Gold on Elapsed',
	    		   name:'GoldonElapsed'
	    	   },
	    	   {
	    		   columnWidth:.2,
	    		   xtype:'checkbox',
	    		   labelWidth:170,
	    		   fieldLabel:'Include Travel in Work Total',
	    		   name:'IncludeTravelinWorkTotal'
	    	   },
	    	   {
	    		   columnWidth:.2,
	    		   xtype:'customtextfield',
	    		   labelWidth:120,
	    		   fieldLabel:'Daily Unpaid Travel',
	    		   name:'DailyUnpaidTravel'
	    	   }
	    	          ]
	       },
	       
	       /*end of third Row*/
	       
	       /* forth Row*/
	       
	       {
	    	   xtype:'container',
	    	   defaults:{
	    		   padding:'5 0 0 10'
	    		   },
	    	   layout:{
		    		type:'column',
		    		pack:'start'
		    	},
	    	   items:[
	    	          {
	    	       //columnWidth:.25,
	    		   xtype:'displayfield',
	    		   fieldLabel:'Display',
	    		   labelStyle:'visibility:hidden',
	    		   labelWidth:110
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       padding:'45 0 0 0',
	    		   xtype:'label',
	    		   text:'100'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       padding:'45 0 0 0',
	    		   xtype:'label',
	    		   text:'150'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       padding:'45 0 0 0',
	    		   xtype:'label',
	    		   text:'200'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   padding:'45 0 0 0',
	    		   value:'250'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   padding:'45 0 0 0',
	    		   value:'300'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   padding:'45 0 0 0',
	    		   value:'400'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   padding:'45 0 0 0',
	    		   value:'500'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   padding:'45 0 0 0',
	    		   value:'600'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    		   xtype:'label',
	    		   padding:'36 0 0 2',
	    		   text:'Gold after'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    		   xtype:'label',
	    		   text:'Gold Rnd 1st Hr'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    		   xtype:'label',
	    		   text:'Apply OT Ceiling'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    		   xtype:'label',
	    		   text:''
	    	   },
	    	   {
	    	       columnWidth:.06,
	    		   xtype:'label',
	    		   text:'Short Week Proration %'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    		   xtype:'label',
	    		   text:'Travel Min Mult'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    		   xtype:'label',
	    		   text:'Travel Max Mult'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'label',
	    		   text:'Travel Incl. In Min Call'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'label',
	    		   text:'Travel > MC Cnts To Gold'
	    	   },
	    	   {
	    	       columnWidth:.06,
	    		   xtype:'label',
	    		   text:'Premium Day'
	    	   }
	    	          ]
	       },
	       /* end of forth Row*/
	       
	       /*fifth Row*/
	       {
	    	   xtype:'container',
	    	   defaults:{
	    		   padding:'5 0 0 10'
	    		   },
	    	   layout:{
		    		type:'column',
		    		pack:'start'
		    	},
	    	   items:[
	    	          {
	    	       //columnWidth:.10,
	    		   xtype:'displayfield',
	    		   fieldLabel:'Day 1-5',
	    		   labelWidth:110
	    	   },
	    	   {
	    	       columnWidth:.04,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   padding:'5 0 0 0',
	    		   value:'99.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 2',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       margin:'0 0 0 10px',
	    		   xtype:'checkbox',
	    		   fieldLabel:''
	    	   },
	    	   {
	    	       columnWidth:.04,
	    		   xtype:'checkbox',
	    		   margin:'0 0 0 10px',
	    		   fieldLabel:''
	    	   },
	    	   {
	    	       columnWidth:.04,
	    		   xtype:'label',
	    		   text:''
	    	   },
	    	   {
	    	       columnWidth:.06,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    		   value:'0'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    		   value:'0'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'checkbox',
	    		   margin:'0 0 0 10px',
	    		   fieldLabel:''
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'checkbox',
	    		  
	    		   fieldLabel:''
	    	   },
	    	   {
	    	       columnWidth:.06,
	    	       //margin:'0px 0px 0px 0px',
	    	       style:"margin:0 0 0 0 !important;",
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   value:'0.0000'
	    	   }
	    	     ]
	       },
	       /*end of  fifth Row*/
	       
	       /*six Row*/
	       
	       {
	    	   xtype:'container',
	    	   defaults:{
	    		   padding:'5 0 0 10'
	    		   },
	    	   layout:{
		    		type:'column',
		    		pack:'start'
		    	},
	    	   items:[
	    	          {
	    	       //columnWidth:.10,
	    		   xtype:'displayfield',
	    		   fieldLabel:'Day 6',
	    		   labelWidth:110
	    	   },
	    	   {
	    	       columnWidth:.04,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   padding:'5 0 0 0',
	    		   value:'99.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 2',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       margin:'0 0 0 10px',
	    		   xtype:'checkbox',
	    		   fieldLabel:''
	    	   },
	    	   {
	    	       columnWidth:.04,
	    		   xtype:'checkbox',
	    		   margin:'0 0 0 10px',
	    		   fieldLabel:''
	    	   },
	    	   {
	    	       columnWidth:.04,
	    		   xtype:'label',
	    		   text:''
	    	   },
	    	   {
	    	       columnWidth:.06,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    		   value:'0'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    		   value:'0'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'checkbox',
	    		   margin:'0 0 0 10px',
	    		   fieldLabel:''
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'checkbox',
	    		  
	    		   fieldLabel:''
	    	   },
	    	   {
	    	       columnWidth:.06,
	    	       //margin:'0px 0px 0px 0px',
	    	       style:"margin:0 0 0 0 !important;",
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   value:'0.0000'
	    	   }
	    	     ]
	       },
	       /*end of six Row*/
	       
	       /*seven row*/
	       {
	    	   xtype:'container',
	    	   defaults:{
	    		   padding:'5 0 0 10'
	    		   },
	    	   layout:{
		    		type:'column',
		    		pack:'start'
		    	},
	    	   items:[
	    	          {
	    	       //columnWidth:.10,
	    		   xtype:'displayfield',
	    		   fieldLabel:'Day 7',
	    		   labelWidth:110
	    	   },
	    	   {
	    	       columnWidth:.04,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   padding:'5 0 0 0',
	    		   value:'99.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 2',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       margin:'0 0 0 10px',
	    		   xtype:'checkbox',
	    		   fieldLabel:''
	    	   },
	    	   {
	    	       columnWidth:.04,
	    		   xtype:'checkbox',
	    		   margin:'0 0 0 10px',
	    		   fieldLabel:''
	    	   },
	    	   {
	    	       columnWidth:.04,
	    		   xtype:'label',
	    		   text:''
	    	   },
	    	   {
	    	       columnWidth:.06,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    		   value:'0'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    		   value:'0'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'checkbox',
	    		   margin:'0 0 0 10px',
	    		   fieldLabel:''
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'checkbox',
	    		  
	    		   fieldLabel:''
	    	   },
	    	   {
	    	       columnWidth:.06,
	    	       style:"margin:0 0 0 0 !important;",
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   value:'0.0000'
	    	   }
	    	     ]
	       },
	       
	       /*end of seven row*/
	       
	       /*eight row*/
	       {
	    	   xtype:'container',
	    	   defaults:{
	    		   padding:'5 0 0 10'
	    		   },
	    	   layout:{
		    		type:'column',
		    		pack:'start'
		    	},
	    	   items:[
	    	          {
	    	       //columnWidth:.10,
	    		   xtype:'displayfield',
	    		   fieldLabel:'Holiday',
	    		   labelWidth:110
	    	   },
	    	   {
	    	       columnWidth:.04,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   padding:'5 0 0 0',
	    		   value:'99.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 0',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    	       padding:'5 0 0 2',
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.04,
	    	       margin:'0 0 0 10px',
	    		   xtype:'checkbox',
	    		   fieldLabel:''
	    	   },
	    	   {
	    	       columnWidth:.04,
	    		   xtype:'checkbox',
	    		   margin:'0 0 0 10px',
	    		   fieldLabel:''
	    	   },
	    	   {
	    	       columnWidth:.04,
	    		   xtype:'label',
	    		   text:''
	    	   },
	    	   {
	    	       columnWidth:.06,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   value:'0.00'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    		   value:'0'
	    	   },
	    	   {
	    	       columnWidth:.05,
	    	       xtype:'numberfield',
	    	       hideTrigger:true,
	    		   value:'0'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'checkbox',
	    		   margin:'0 0 0 10px',
	    		   fieldLabel:''
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'checkbox',
	    		  
	    		   fieldLabel:''
	    	   },
	    	   {
	    	       columnWidth:.06,
	    	       style:"margin:0 0 0 0 !important;",
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   value:'0.0000'
	    	   }
	    	     ]
	       }
	       /*end of eight row*/
	       ]
});