/**
* system's Other Pay Definition Details
* @author svangara
*/
Ext.define('CapsPay.view.system.otherpaydefinition.OtherPayDefDetail',{
	extend:'Ext.container.Container',
	xtype:'system-otherpaydefdetail',
	title:'Other Pay Definition',
	
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.system.otherpaydefinition.OtherPayDefDetailModel',
	          'CapsPay.view.system.otherpaydefinition.OtherPayDefDetailController',
	          'CapsPay.view.system.otherpaydefinition.OtherPayDefForm',
	          'CapsPay.view.system.otherpaydefinition.OtherPayDefGrid'
	          ],
	controller:'otherpaydefviewctrl',
	viewModel:{
		type:'otherpaydefviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'otherpaydefgrid',
	formObjXtype:'otherpaydefform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'otherpaydefgrid',
        	region:'center',
        	bind:{
        		store:'{systemOtherPayDef}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		selectionchange:'onOtherPayDefSelect'
        	}
        	},
        {
			xtype:'otherpaydefform',
			url:'',//CapsPay.util.Helper.getServicePath()+'Employees.json',
			region:'south',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'otherpaydefform'
		}
       
       ]
});