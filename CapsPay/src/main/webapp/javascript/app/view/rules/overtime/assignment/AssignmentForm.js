/**
 * OT rule assignment form view
 * @author kshahu
 */

Ext.define('CapsPay.view.rules.overtime.assignment.AssignmentForm',{
	extend:'CapsPay.view.common.CommonForm',
	requires:['CapsPay.view.common.CommonForm','CapsPay.view.common.CommonCombo'],
	xtype:'app-otassignmentform',
	bodyPadding:'10 10 10 10',
	autoScroll:true,
	isDuplicateBtn:false,
	defaults:{
	labelWidth:150	 
	},
	items:[
	       {
			xtype:'app-commoncombo',
			fieldLabel:'Union Local',
			width:'40%',
			bind:{store:'{unionLocalList}'},
			name:'UnionId'
		    },
		    {
			xtype:'app-commoncombo',
			fieldLabel:'Schedule',
			width:'40%',
			bind:{store:'{scheduleList}'},
			name:'Schedule'
		    },
		    {
			xtype:'app-commoncombo',
			fieldLabel:'Occ Code',
			anchor:'40%',
			bind:{store:'{occCodeList}'},
			name:'OccCode'
		    },
		    {
			xtype:'app-commoncombo',
			fieldLabel:'Budget',
			anchor:'40%',
			bind:{store:'{budgetList}'},
			name:'Budget'
		    },
		    {
			xtype:'app-commoncombo',
			fieldLabel:'Special Rule',
			anchor:'40%',
			bind:{store:'{specialRuleList}'},
			name:'SpecialRule'
		    },
		    {
			xtype:'app-commoncombo',
			fieldLabel:'Work State',
			anchor:'30%',
			bind:{store:'{workStateList}'},
			name:'WorkState'
		    },
		    {
			xtype:'app-commoncombo',
			fieldLabel:'Project Category',
			anchor:'30%',
			bind:{store:'{projectCategoryList}'},
			name:'Category'
		    },
		    {
			xtype:'app-commoncombo',
			fieldLabel:'Work Zone',
			anchor:'30%',
			bind:{store:'{workZoneList}'},
			name:'WorkZone'
		    },
		    {
			xtype:'app-commoncombo',
			fieldLabel:'Prod',
			anchor:'30%',
			bind:{store:'{prodList}'},
			name:'Prod'
		    },
		    {
			xtype:'app-commoncombo',
			fieldLabel:'Holiday',
			anchor:'40%',
			bind:{store:'{holidayList}'},
			name:'HolidayCode'
		    },
		    {
			xtype:'numberfield',
			fieldLabel:'Number of Days Worked',
			allowDecimals:false,
			hideTrigger:true,
			anchor:'30%',
			minValue:0,
			name:'NoOfDaysWorked'
		    },
		    {
		    xtype:'fieldcontainer',
		    fieldLabel:'Day Type',
			width:'100%',
		    layout:{
		    	type:'hbox'
		    },
		    items:[
				   {
					xtype:'app-commoncombo',
					bind:{store:'{dayTypeList}'},
					width:'30%',
					name:'DayType'
				    },
				    {
					xtype:'app-commoncombo',
					padding:'0 0 0 20',
					bind:{store:'{dayNumberList}'},
					width:'30%',
					name:'DayOfWeek'
				    }
		           ]
		    },
		    {
			xtype:'app-commoncombo',
			fieldLabel:'Day Number',
			anchor:'40%',
			bind:{store:'{dayNumberList}'},
			name:'DayNumber'
			}
	       ]
});