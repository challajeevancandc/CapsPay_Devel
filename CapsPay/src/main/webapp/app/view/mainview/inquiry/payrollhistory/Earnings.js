/**
 * Main's inquiry - Payroll History's Earning view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.inquiry.payrollhistory.Earnings', {
	extend : 'Ext.form.Panel',
	xtype : 'inquiry-payrollhistory-earnings',
	items:[{
		xtype:'fieldset',
		title : 'Earnings',
		border : false,
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			columnWidth : 0.4,
			xtype : 'container',
			layout : {
				type : 'vbox',
				pack : 'start'
			},
			defaults : {
				labelSeparator : '',
				cls:'lbl-cls'
			},
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'None',
				labelStyle : 'visibility:hidden;font-weight:bold;'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Regular'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Overtime'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Holiday'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Vacation'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Personal'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Sick'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Earnings'
			}, {
				xtype : 'displayfield',
				fieldLabel : ''
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Other Taxable'
			}, {
				xtype : 'displayfield',
				labelWidth : 120,
				fieldLabel : 'Other Non-taxable'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Tips'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Prepaid'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Total Wages'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Total Deductions'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Federal Tax'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'State Tax'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Local Tax'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Net Amount'
			} ]
		}, {
			columnWidth : 0.3,
			xtype : 'container',
			layout : {
				type : 'vbox',
				pack : 'start'
			},
			defaults : {
				labelSeparator : '',
				value : '',
				cls:'lbl-cls'
			},
			items : [ {
				xtype : 'displayfield',
				labelStyle : 'font-weight:bold;',
				value : '',
				fieldLabel : 'Hours'
			}, {
				xtype : 'displayfield',
				name : 'regularHours',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'overtimeHours',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'holidayHours',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'vacationHours',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'personalHours',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'sickHours',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'hoursTotal',
				reference : 'earningHours',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				fieldLabel : '',
				value : '',
				labelStyle : 'visibility:hidden;'
			} ]
		}, {
			columnWidth : 0.3,
			xtype : 'container',
			layout : {
				type : 'vbox',
				pack : 'start'
			},
			defaults : {
				value : '',
				labelSeparator : '',
				//style : 'font-size:10px;',
				cls:'lbl-cls'
			},
			items : [ {
				xtype : 'displayfield',
				labelStyle : 'font-weight:bold;',
				value : '',
				fieldLabel : 'Wages'
			}, {
				xtype : 'displayfield',
				name : 'regularWages',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'overtimeWages',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'holidayWages',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'vacationWages',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'personalWages',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'sickWages',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'earningWages',
				reference : 'earningWage',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				fieldLabel : '',
				value : '',
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'displayfield',
				name : 'otherTaxableWages',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'otherNonTaxableWages',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'tips',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'prepaid',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'wagesTotal',
				reference : 'wagesTotal',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'deductionsTotal',
				reference : 'deductionsTotal',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				reference : 'federalTaxTotal',
				name : 'federalTaxTotal',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'stateTaxTotal',
				reference : 'stateTaxTotal',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'localTaxTotal',
				reference : 'localTaxTotal',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'netAmount',
				reference : 'netAmountfield',
				renderer : Ext.util.Format.numberRenderer('0.00')
			} ]
		} ]
	}]
	
});