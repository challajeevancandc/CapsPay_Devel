/**
 * Invoice - CheckNumber window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.printreport.PrintReportWindow', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.mainview.eor.invoicing.printreport.PrintReportWindowController'],
	controller : 'eor-invoicing-printreport-printreportwindow-viewctrl',
	modal : true,
	autoShow : true,
	width : 200,
	height : 100,
	title : 'Number of Copies',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'form',
		border : false,
		reference : 'printReportWindowForm',
		bodyPadding : 5,
		defaults : {
			labelWidth : 120,
			labelSeparator : ''
		},
		items : [{
			xtype : 'fieldcontainer',
			layout : {
				type : 'hbox',
				pack : 'center'
			},
			items : [{
				xtype : 'numberfield',
				fieldLabel : '',
				width : 100,
				hideTrigger : true,
				keyNavEnabled : false,
				mouseWheelEnabled : false,
				reference : 'numberOfCopies',
				value : '1',
				name : 'copies'
			}]
		},{
			xtype : 'fieldcontainer',
			layout : {
				type : 'hbox',
				pack : 'center'
			},
			items : [{
				xtype : 'button',
				text : 'Print',
				handler : 'onPrintBtnClick'
			}]
		}]
	}

	]
});