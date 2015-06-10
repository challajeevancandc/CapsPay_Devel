/**
 * Meal Penalty rule assignment form  view 
 * @author kshahu
 * */

Ext.define('CapsPay.view.rules.mealpenalty.assignment.MPAssignmentForm',{
	extend:'CapsPay.view.common.CommonForm',
	requires:['CapsPay.view.common.CommonForm','CapsPay.view.common.CommonCombo'],
	xtype:'app-mpassignmentform',
	bodyPadding:'10 10 10 10',
	autoScroll:true,
	isDuplicateBtn:false,
	defaults:{
	labelWidth:110	
	},
	items:[
			{
			xtype:'container',
			layout:'column',
			items:[{
				columnWidth:.4,
				xtype:'container',
				defaults:{
					labelWidth:110	
					},
				layout:{
					type:'vbox',
					align:'stretch',
					pack:'start'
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
				    }
				
				]
				},
				{
				columnWidth:.4,
				padding:'0 0 0 20',
				xtype:'textarea',
				height:100,
				name:'Description'
				}]
			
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
			fieldLabel:'MP Penalty Rule',
			anchor:'40%',
			bind:{store:'{mealPenaltyRulesList}'},
			name:'MpName'
		    }
	       ]
});