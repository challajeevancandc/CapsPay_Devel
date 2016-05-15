/**
 * Invoice - CheckNumber window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.CheckNumberWindow',
{
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.mainview.eor.invoicing.CheckNumberWindowController'],
	controller : 'eor-invoicing-checknumberwindow-viewctrl',
//	viewModel : {
//		type : 'project-batches-copytodiffprojectwindow-viewmodel'
//	},
	modal : true,
	autoShow : true,
	width : 300,
	height : 170,
	title : 'Check numbers',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'form',
		border : false,
		reference : 'checkNumberWindowForm',
		bodyPadding : 5,
		defaults : {
			labelWidth : 120,
			labelSeparator : '',
			margin : '10 0 10 0'
		},
		items : [
				{
					xtype : 'numberfield',
					fieldLabel : 'Check Number Start',
					anchor : '90%',
					reference : 'checkNumberStart',
					name : 'checkNumberStart'
				},
				{
					xtype : 'numberfield',
					fieldLabel : 'Check Number Stop',
					anchor : '90%',
					reference : 'checkNumberStop',
					name : 'checkNumberStop'
				},
				{
					xtype : 'fieldcontainer',
					layout : {
						type : 'hbox',
						pack : 'center'
					},
					items : [{
						xtype : 'button',
						text : 'Submit',
						handler : 'onSumbitBtnClick'
					} ]
				} ]
	}

	]
});