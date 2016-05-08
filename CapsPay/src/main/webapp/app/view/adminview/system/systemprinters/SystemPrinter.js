/**
 * system's SystemPrinter details
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.systemprinters.SystemPrinter', {
	extend : 'Ext.container.Container',
	xtype : 'system-systemprinter',
	title : 'System Printers',

	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.system.systemprinters.SystemPrinterModel',
			'CapsPay.view.adminview.system.systemprinters.SystemPrinterController',
			'CapsPay.view.adminview.system.systemprinters.SystemPrinterForm' ],
	controller : 'system-systemprinter-viewctrl',
	viewModel : {
		type : 'system-systemprinter-viewmodel'
	},
	//added property to get the grid object and form  dynamically
	gridReference : 'systemPrinterGrid',
	formReference : 'systemPrinterForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		enableGridFilter : true,
		//this model  name property is used to add  column level filter based upon model data type
		modelName : 'CapsPay.model.system.SystemPrinter',
		reference : 'systemPrinterGrid',
		region : 'center',
		//titleText : 'System Printers',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Printer Id',
			dataIndex : 'printerId',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Printer Name',
			dataIndex : 'printerName',
			minWidth : 260,
			flex : 1,
			filterField:true
		}, {
			text : 'Office',
			dataIndex : 'officeName',
			minWidth : 260,
			flex : 1,
			filterField:true
		}, {
			text : 'Report Printer',
			dataIndex : 'reportPrinter',
			minWidth : 260,
			flex : 1,
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
		}, {
			text : 'Check Printer',
			dataIndex : 'checkPrinter',
			minWidth : 260,
			flex : 1,
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
		} ],
		bind : {
			store : '{systemSystemPrinter}'
		},
		flex : 2,
		split : true
	}, {
		xtype : 'system-systemprinterform',
		url : 'systemPrinterController/saveOrUpdateSystemPrinter',
		region : 'south',
//		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'SuPrinter',
		reference : 'systemPrinterForm'
	}

	]
});