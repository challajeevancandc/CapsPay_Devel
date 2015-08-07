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
				//style : 'font-size:10px !important;min-height:18px;',
				cls:'lbl-cls'
			},
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'None',
				labelStyle : 'visibility:hidden;font-weight:bold;'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Regular',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Overtime',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Holiday',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Vacation',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Personal',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Sick',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Earnings',
			}, {
				xtype : 'displayfield',
				fieldLabel : ''
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Other Taxable',
			}, {
				xtype : 'displayfield',
				labelWidth : 120,
				fieldLabel : 'Other Non-taxable',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Tips',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Prepaid',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Total Wages',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Total Deductions',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Federal Tax',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'State Tax',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Local Tax',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Net Amount',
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
				value : '0.00',
				//style : 'font-size:10px;',
				cls:'lbl-cls'
			},
			items : [ {
				xtype : 'displayfield',
				labelStyle : 'font-weight:bold;',
				value : '',
				fieldLabel : 'Hours'
			}, {
				xtype : 'displayfield',
				name : 'regularHrs'
			}, {
				xtype : 'displayfield',
				name : 'overtimeHrs'
			}, {
				xtype : 'displayfield',
				name : 'holidayHrs'
			}, {
				xtype : 'displayfield',
				name : 'vacationHrs'
			}, {
				xtype : 'displayfield',
				name : 'personalHrs'
			}, {
				xtype : 'displayfield',
				name : 'sickHrs'
			}, {
				xtype : 'displayfield',
				name : 'earningHrs'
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
				value : '0.00',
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
				name : 'regularWages'
			}, {
				xtype : 'displayfield',
				name : 'overtimeWages'
			}, {
				xtype : 'displayfield',
				name : 'holidayWages'
			}, {
				xtype : 'displayfield',
				name : 'vacationWages'
			}, {
				xtype : 'displayfield',
				name : 'personalWages'
			}, {
				xtype : 'displayfield',
				name : 'sickWages'
			}, {
				xtype : 'displayfield',
				name : 'earningWages'
			}, {
				xtype : 'displayfield',
				fieldLabel : '',
				value : '',
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'displayfield',
				name : 'otherTaxableWages',
			}, {
				xtype : 'displayfield',
				name : 'otherNonTaxableWages',
			}, {
				xtype : 'displayfield',
				name : 'tipsWages',
			}, {
				xtype : 'displayfield',
				name : 'prepaidWages',
			}, {
				xtype : 'displayfield',
				name : 'totalWages',
			}, {
				xtype : 'displayfield',
				name : 'totalDeductionsWages',
			}, {
				xtype : 'displayfield',
				name : 'federalTaxWages',
			}, {
				xtype : 'displayfield',
				name : 'stateTaxWages',
			}, {
				xtype : 'displayfield',
				name : 'localTaxWages',
			}, {
				xtype : 'displayfield',
				name : 'netAmountWages',
			} ]
		} ]
	}]
	
});