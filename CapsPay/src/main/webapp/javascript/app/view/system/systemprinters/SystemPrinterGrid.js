/**
 * This is SystemPrinter grid view
 * @author svangara
 */

Ext.define('CapsPay.view.system.systemprinters.SystemPrinterGrid',{
	extend:'Ext.grid.Panel',
	xtype:'systemprintergrid',
	title:'System Printers',
	columns:[
	         {xtype: 'rownumberer',width:40},
	         {text:'idPrinter',dataIndex:'idPrinter',hidden:true},
	         {text:'Printer Name',dataIndex:'printerName',width:260},
	         {text:'Office',dataIndex:'officeName',width:260},
	         {text:'Report Printer',dataIndex:'reportPrinter',width:260},
	         {text:'Check Printer',dataIndex:'checkPrinter',width:260},

	         
	         ]
});