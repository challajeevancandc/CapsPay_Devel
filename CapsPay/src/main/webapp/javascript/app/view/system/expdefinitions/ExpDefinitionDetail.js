/**
* system's ExpDefinition details
* @author svangara
*/

Ext.define('CapsPay.view.system.expdefinitions.ExpDefinitionDetail',{
	extend:'Ext.container.Container',
	xtype:'system-expdefinitiondetail',
	title:'Expense Definition',
	
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.system.expdefinitions.ExpDefinitionDetailModel',
	          'CapsPay.view.system.expdefinitions.ExpDefinitionDetailController',
	          'CapsPay.view.system.expdefinitions.ExpDefinitionForm',
	          'CapsPay.view.system.expdefinitions.ExpDefinitionGrid'
	          ],
	controller:'expdefinitionviewctrl',
	viewModel:{
		type:'expdefinitionviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'expdefinitiongrid',
	formObjXtype:'expdefinitionform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'expdefinitiongrid',
        	region:'center',
        	bind:{
        		store:'{systemExpDefinition}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		selectionchange:'onExpDefinitionSelect'
        	}
        	},
        {
			xtype:'expdefinitionform',
			url:'',//CapsPay.util.Helper.getServicePath()+'Employees.json',
			region:'south',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'expdefinitionform'
		}
       
       ]
});