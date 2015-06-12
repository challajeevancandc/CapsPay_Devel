/**
* system's Work Status details
* @author svangara
*/

Ext.define('CapsPay.view.system.workstatus.WorkStatusDetail',{
	extend:'Ext.container.Container',
	xtype:'system-workstatusdetail',
	title:'Work Status by Contract Type',
	
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.system.workstatus.WorkStatusDetailModel',
	          'CapsPay.view.system.workstatus.WorkStatusDetailController',
	          'CapsPay.view.system.workstatus.WorkStatusForm',
	          'CapsPay.view.system.workstatus.WorkStatusGrid'
	          ],
	controller:'workstatusviewctrl',
	viewModel:{
		type:'workstatusviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'workstatusgrid',
	formObjXtype:'workstatusform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'workstatusgrid',
        	
        	region:'center',
        	bind:{
        		store:'{systemWorkStatus}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		selectionchange:'onWorkStatusSelect'
        	}
        	},
        {
			xtype:'workstatusform',
			url:'',//CapsPay.util.Helper.getServicePath()+'Employees.json',
			region:'south',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'workstatusform'
		}
       
       ]
});