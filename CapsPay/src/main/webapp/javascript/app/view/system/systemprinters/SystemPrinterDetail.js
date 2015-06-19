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
	          'CapsPay.view.system.systemprinters.SystemPrinterForm'//,
	          //'CapsPay.view.system.systemprinters.SystemPrinterGrid'
	          ],
	controller:'systemprinterviewctrl',
	viewModel:{
		type:'systemprinterviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'customgrid',
	formObjXtype:'systemprinterform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'customgrid',
        	region:'center',
        	titleText:'System Printers',
        	columns:[
        	         {xtype: 'rownumberer',width:40},
        	         {text:'idPrinter',dataIndex:'idPrinter',minWidth:100,flex:1,hidden:true},
        	         {text:'Printer Name',dataIndex:'printerName',minWidth:260,flex:1},
        	         {text:'Office',dataIndex:'officeName',minWidth:260,flex:1},
        	         {text:'Report Printer',dataIndex:'reportPrinter',minWidth:260,flex:1},
        	         {text:'Check Printer',dataIndex:'checkPrinter',minWidth:260,flex:1}
        	         ],
        	bind:{
        		store:'{systemSystemPrinter}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		itemclick:'onSystemPrinterSelect'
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