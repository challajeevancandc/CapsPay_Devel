/*
 * Meal Penalty rules detail view 
 * @author kshahu
 * */

Ext.define('CapsPay.view.rules.mealpenalty.mprules.MPRulesDetail',{
	extend:'Ext.container.Container',
	xtype:'app-mprulesdetail',
	title:'Meal Penalty Rules',
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.rules.mealpenalty.mprules.MPRulesDetailController',
	          'CapsPay.view.rules.mealpenalty.mprules.MPRulesDetailModel',
	          'CapsPay.view.rules.mealpenalty.mprules.MPRulesForm',
	          'Ext.grid.Panel',
	          'Ext.grid.filters.Filters',
	          'CapsPay.view.common.CustomGrid'
	          ],
	controller:'mpruledetailctrl',
	viewModel:{
		type:'mprulesviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'customgrid',
	formObjXtype:'mprulesform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	}
	,
 items:[
        {	region:'center',
        	xtype:'customgrid',
        	titleText : 'Meal Penalties',
       	    columns: [
       	           {xtype: 'rownumberer',width:40},
       	           {text:'Mp Name',flex:1,dataIndex:'MpName'},
       	           {text:'Description',flex:1,dataIndex:'Description'},
       	           {text:'IdMeal Penalty',width:100,hidden:true,dataIndex:'IdMealPenalty'},
       	           {text:'Update Count',width:100,hidden:true,dataIndex:'UpdateCount'},
       	           {text:'MP Rule Num',width:100,hidden:true,align:'center',dataIndex:'MPRuleNum'}
                     ],
        	bind:{
        		store:'{mpRulesList}'
        	},
        	flex:1
        	,
        	listeners:{
        		selectionchange:'onMPRuleSelect'
        	}
        	},
        {
			xtype:'mprulesform',
			region:'south',
			url:'',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'mprulesform'
		}
       
       ]
});