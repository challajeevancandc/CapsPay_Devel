/**
 * Project - Copy TimeCards window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.RegenerateReportWindow',
{
	extend : 'Ext.window.Window',
	requires : [
			'CapsPay.view.mainview.eor.invoicing.RegenerateReportWindowController',
			'CapsPay.view.mainview.eor.invoicing.RegenerateReportWindowModel' ],
	controller : 'eor-invoicing-regeneratereportwindow-viewctrl',
	viewModel : {
		type : 'eor-invoicing-regeneratereportwindow-viewmodel'
	},
	modal : true,
	autoShow : true,
	width : 280,
	height : 130,
	title : 'Report Group',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'form',
		border : false,
		reference : 'regenerateReportWindowForm',
		bodyPadding : 5,
		defaults : {
			labelSeparator : '',
			margin : '10 10 10 10'
		},
		items : [
				{
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'reportGroupId',
					displayField : 'reportGroupCode',
					queryMode : 'local',
					forceSelection : true,
					anchor : '70%',
					listConfig : {
						minWidth : 100
					},
					bind : {
						store : '{reportGroupComboWithDetailList}'
					},
					reference : 'reportGroupCmb',
					name : 'reportGroupId'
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
						handler : 'onSubmitBtnClick'
					}]
				}]
	}

	]
});