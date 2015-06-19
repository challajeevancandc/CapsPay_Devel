/**
 * overtime rules detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.rules.overtime.otrules.OTRulesDetail',{
	extend:'Ext.container.Container',
	xtype:'otrulesdetail',
	title:'OT Rules',
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.rules.overtime.otrules.OTRulesDetailController',
	          'CapsPay.view.rules.overtime.otrules.OTRulesDetailModel',
	          'CapsPay.view.rules.overtime.otrules.OTRulesForm',
	          'Ext.grid.Panel',
	          'Ext.grid.filters.Filters',
	          'CapsPay.view.common.CustomGrid'
	          ],
	controller:'otruledetailctrl',
	viewModel:{
		type:'otrulesviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'customgrid',
	formObjXtype:'otrulesform',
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
        	titleText : 'Overtime Rule',
        	//fieldname:'Rule Name',
        	//gridSearchEnabled:false,
        	//searchTextDisplay:'Search rule name...',
        	//plugins: 'gridfilters',
       	    columns: [
       	           {xtype: 'rownumberer',width:40},
                     {
                         text     : 'Rule Name',
                         flex     : 1,
                         dataIndex: 'RuleName'
                     },
                     {
                         text     : 'Description',
                         flex     : 1,
                         dataIndex: 'Description'
                     },
                     {
                         text     : 'Idhg Rule',
                         flex     : 1,
                         hidden:true,
                         dataIndex: 'IdhgRule'
                     },
                     {
                         text     : 'Update Count',
                         flex     : 1,
                         hidden:true,
                         dataIndex: 'UpdateCount'
                     },
                     {
                         text     : 'Standard',
                         width:100,
                         align:'center',
                         dataIndex: 'Standard'
                     },
                     {
                         text     : 'Active',
                         width:100,
                         align:'center',
                         dataIndex: 'Active'
                     }
                     ],
        	bind:{
        		store:'{otRulesList}'
        	},
        	flex:1
        	,
        	listeners:{
        		selectionchange:'onOTRuleSelect'
        	}
        	},
        {
			xtype:'otrulesform',
			region:'south',
			url:'',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'otrulesform'
		}
       
       ]
});