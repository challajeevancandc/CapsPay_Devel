/**
 * Timecard w4Info window view
 * 
 * @author shaun
 */

Ext.define('CapsPay.view.timecard.w4info.W4Info', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.timecard.w4info.W4InfoController', 'Ext.window.Window'],
	controller : 'timecard-w4info-viewctrl',
	modal : true,
	autoShow : true,
	width : 600,
	height : 300,
	closable : true,
	title : 'W4Info',
	layout : 'fit',
	items : [{
		xtype : 'form',
		reference : 'w4InfoForm',
		bodyPadding : 5,
		layout : {
			type : 'vbox',
			align : 'stretch',
			pack : 'start'
		  },
		items : [{
			xtype : 'displayfield',
			fieldLabel : 'Name',
			labelWidth : 120,
			reference : 'nameItem',
			name : 'name'

		}, {
			xtype : 'displayfield',
			fieldLabel : 'Federal Filing Status',
			labelWidth : 120,
			name : 'currentW4FederalFilingStatus'
				
		},{
			xtype : 'container',
			margin : 5,
			layout : {
				type : 'column',
				pack : 'start'
			},
			items : [{
				xtype : 'container',
				layout : 'vbox',
				defaults : {
					labelWidth : 80,
					labelSeparator : ''
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Federal',
					labelSeparator : '',
					labelStyle : 'font-weight:bold;'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Allowances :',
					name : 'w4FederalNumAllowances',
					reference : 'numAllowances'
				}, {
					xtype : 'displayfield',
					fieldLabel : "Addt'l W/H :",
					name : 'currentW4FederalExtraWithholding',
					reference : 'additionalWh'
				}]
			}, {
				xtype : 'container',
				margin : '0 0 0 80',
				layout : 'vbox',
				defaults : {
					labelWidth : 160,
					labelSeparator : ''
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Federal',
					labelSeparator : '',
					labelStyle : 'font-weight:bold;'
				},	{
					xtype : 'displayfield',
					fieldLabel : '(3) Dependent Amounts :',
					width : 220,
					reference : 'dependentAmt',
					name : 'currentW4FederalDependentAmounts'
				}, {
					xtype : 'displayfield',
					fieldLabel : '(4a) Other Income :',
					width : 220,
					reference : 'otherIncome',
					name : 'currentW4FederalOtherIncome'
				}, {
					xtype : 'displayfield',
					fieldLabel : '(4b) Deductions :',
					width : 220,
					reference : 'deductions',
					name : 'currentW4FederalDeductions'
				}, {
					xtype : 'displayfield',
					fieldLabel : '(4c) Extra Withholding :',
					width : 220,
					reference : 'extraWh',
					name : 'currentW4FederalExtraWithholding'
				}]
			}]
		}]
	}]
});