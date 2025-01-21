/**
 * Invoice - CheckNumber window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.exportreport.ExportReportWindow', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.mainview.eor.invoicing.exportreport.ExportReportWindowController'],
	controller : 'eor-invoicing-exportreport-exportreportwindow-viewctrl',
	modal : true,
	autoShow : false,
	width : 300,
	height : 110,
	title : '',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'form',
		border : false,
		reference : 'exportReportWindowForm',
		bodyPadding : 5,
		defaults : {
			labelWidth : 150,
			labelSeparator : '',
			margin : '10 0 10 0'
		},
		items : [{
			xtype : 'fieldcontainer',
			layout : {
				type : 'vbox',
				pack : 'center'
			},
			items : [{
				xtype : 'fieldcontainer',
				margin : '0 0 10 15',
				layout : {
					type : 'hbox',
					pack : 'center'
				},
				items : [{
					xtype : 'button',
					text : 'Export to Directory',
					handler : 'onExportToDirectoryBtnClick'
				},{
					xtype : 'button',
					text : 'Export to Email',
					margin : '0 0 0 15',
					handler : 'onExportToEmailBtnClick'
				}]
			}, {
				xtype : 'button',
				text : 'Export to Drive',
				margin : '0 0 0 90',
				handler : 'onExportToDriveBtnClick'
			}]
		}]
	}, {
		listeners : {
			afterrender : 'onAfterRender'
		}
	}]
});