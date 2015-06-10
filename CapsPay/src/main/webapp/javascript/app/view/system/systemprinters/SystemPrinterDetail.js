/**
* system's SystemPrinter details
* @author svangara
*/

Ext.define('CapsPay.view.system.systemprinters.SystemPrinterDetail',{
	extend:'Ext.container.Container',
	xtype:'system-systemprinterdetail',
	title:'System Printers',
	
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.system.systemprinters.SystemPrinterDetailModel',
	          'CapsPay.view.system.systemprinters.SystemPrinterDetailController',
	          'CapsPay.view.system.systemprinters.SystemPrinterForm',
	          'CapsPay.view.system.systemprinters.SystemPrinterGrid'
	          ],
	controller:'systemprinterviewctrl',
	viewModel:{
		type:'systemprinterviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'systemprintergrid',
	formObjXtype:'systemprinterform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'systemprintergrid',
        	region:'center',
        	bind:{
        		store:'{systemSystemPrinter}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		selectionchange:'onSystemPrinterSelect'
        	}
        	},
        {
			xtype:'systemprinterform',
			url:'',//CapsPay.util.Helper.getServicePath()+'Employees.json',
			region:'south',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'systemprinterform'
		}
       
       ]
});