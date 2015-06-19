/**
 * overtime long day form view
 * @author kshahu
 */

Ext.define('CapsPay.view.rules.overtime.longday.LongDayForm',{
	extend:'CapsPay.view.common.CustomForm',
	requires:['CapsPay.view.common.CustomForm'],
	xtype:'otlongdayform',
	bodyPadding:'10 10 10 10',
	autoScroll:true,
	layout:{
		type:'vbox',
		align:'stretch',
		pack:'start'
	},
	items:[
	       {
		xtype:'customtextfield',
		fieldLabel:'Long Day Rule Name',
		style:'width:60% !important',
		labelWidth:130,
		name:'LongDayName'
	},
	{
		xtype:'customtextarea',
		fieldLabel:'Description',
		style:'width:60% !important',
		labelWidth:130,
		name:'Description'
	},
	{
		xtype:'checkbox',
		fieldLabel:'Is Active',
		labelWidth:130,
		name:'IsActive'
	},{
		
		xtype:'fieldcontainer',
		componentCls:'fieldMarginCls',
		layout:{
			type:'hbox',
			align:'stretch',
			pack:'start'
		},
		defaults:{
			labelAlign:'top',
			labelSeparator:'',
			padding:'0 0 0 10'
		},
		
		items:[
		       {
			xtype:'numberfield',
			hideTrigger:true,
			fieldLabel:'Num Hours',
			labelWidth:30,
			padding:'0 0 0 5',
			width:'10%',
			value:0,
			name:'NoOfHours'
		    },
		    {
		    	xtype:'checkbox',
		    	fieldLabel:'Elapsed',
		    	width:'10%',
		    	name:'ElapsedHrs'
		    },
		    {
				xtype:'numberfield',
				hideTrigger:true,
				fieldLabel:'Penalty Hours',
				width:'10%',
				name:'PenaltyStartHrs'
		    },
		    {
		    	xtype:'checkbox',
		    	fieldLabel:'Include Travel',
		    	width:'10%',
		    	name:'IncludeTravel'
		    },
		    {
		    	xtype:'checkbox',
		    	width:'30%',
		    	fieldLabel:'Replace Hours After Penalty',
		    	name:'ReplaceHoursAfterPenalty'
		    }
		       ]
	},
	{
		xtype:'fieldcontainer',
		fieldLabel:'Effective Date',
		labelWidth:130,
		layout:'hbox',
		defaults:{
			padding:'0 0 0 10'
		},
		items:[{
			xtype:'datefield',
			width:'15%',
			padding:'0 0 0 0',
			name:'EffectiveDate'
		},
		{
			xtype:'combo',
			width:'15%',
			//padding:'0 0 0 10',
			valueField:'id',
			displayField:'value',
			queryMode:'local',
			name:''
		}
		]
	},
	/*first row*/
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
	    	       columnWidth:.04,
	    	       padding:'5 0 0 0',
	    		   xtype:'label',
	    		   text:'Band'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'label',
	    		   text:'# of intervals'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'label',
	    		   text:'length in mins'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'label',
	    		   text:'day 1-5 type'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'label',
	    		   text:'day 1-5 penalty'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'label',
	    		   text:'day 6 type'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'label',
	    		   text:'day 6 penalty'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'label',
	    		   text:'day 7 type'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'label',
	    		   text:'day 7 penalty'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'label',
	    		   text:'holiday type'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'label',
	    		   text:'holiday penalty'
	    	   }
	    	   
	    	          ]
	       },
	/*end of first row*/
	       
	       /*second row*/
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
	    	       columnWidth:.04,
	    	       padding:'5 0 0 0',
	    		   xtype:'label',
	    		   text:'1'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   value:'99.00'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'numberfield',
	    		   hideTrigger:true,
	    		   value:'0'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{dayTypeList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{longDayPenaltyList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{dayTypeList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{longDayPenaltyList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{dayTypeList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{longDayPenaltyList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{dayTypeList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{longDayPenaltyList}'}
	    	   }
	    	   
	    	          ]
	       },
	       /*end of second row*/
	       
	       /*third row*/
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
	    	       columnWidth:.04,
	    	       padding:'5 0 0 0',
	    		   xtype:'label',
	    		   text:'2'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   value:'99.00'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'numberfield',
	    		   hideTrigger:true,
	    		   value:'0'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{dayTypeList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{longDayPenaltyList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{dayTypeList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{longDayPenaltyList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{dayTypeList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{longDayPenaltyList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{dayTypeList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{longDayPenaltyList}'}
	    	   }
	    	   
	    	          ]
	       },
	        /*end of third row*/
	        /*fourth row*/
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
	    	       columnWidth:.04,
	    	       padding:'5 0 0 0',
	    		   xtype:'label',
	    		   text:'3'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'numberfield',
	    		   hideTrigger:true,
	    		   value:'99.00'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'numberfield',
	    		   hideTrigger:true,
	    		   value:'0'
	    	   },
	    	   {
	    	       columnWidth:.07,
	    		   xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{dayTypeList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{longDayPenaltyList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{dayTypeList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{longDayPenaltyList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{dayTypeList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{longDayPenaltyList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{dayTypeList}'}
	    	   },
	    	   {
	    	       columnWidth:.07,
	    	       xtype:'combo',
	    		   valueField:'id',
	    		   displayField:'value',
	    		   queryMode:'local',
	    		   bind:{store:'{longDayPenaltyList}'}
	    	   }
	    	   
	    	          ]
	       }
	       /*end of fourth row*/
	       ]
	
});