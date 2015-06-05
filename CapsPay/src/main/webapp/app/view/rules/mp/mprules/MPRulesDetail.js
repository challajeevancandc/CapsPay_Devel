Ext.define('CapsPay.view.rules.mp.mprules.MPRulesDetail',{
	extend:'Ext.container.Container',
	xtype:'app-mprulesdetail',
	title:'Meal Penalty Rules',
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.rules.mp.mprules.MPRulesDetailController',
	          'CapsPay.view.rules.mp.mprules.MPRulesDetailModel',
	          'CapsPay.view.rules.mp.mprules.MPRulesForm',
	          'Ext.grid.Panel',
	          'CapsPay.view.common.SearchGrid'
	          ],
	controller:'mpruledetailctrl',
	viewModel:{
		type:'mprulesviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'searchgrid',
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
        	xtype:'searchgrid',
        	title:'Meal Penalties',
        	searchTextDisplay:'Search rule name...',
       	    columns: [
       	           {xtype: 'rownumberer'},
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