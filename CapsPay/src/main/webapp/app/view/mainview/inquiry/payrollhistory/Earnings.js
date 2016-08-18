/**
 * Main's inquiry - Payroll History's Earning view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.inquiry.payrollhistory.Earnings', {
	extend : 'Ext.form.Panel',
	xtype : 'inquiry-payrollhistory-earnings',
	items : [{
		xtype : 'fieldset',
		title : 'Earnings',
		border : false,
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [{
			columnWidth : 0.5,
			xtype : 'container',
			layout : {
				type : 'vbox',
				pack : 'start'
			},
			defaults : {
				labelSeparator : '',
				// cls:'lbl-cls',
				style : {
					'font-size' : '32px'
				}
			},
			items : [/*{
				xtype : 'displayfield',
				fieldLabel : 'None',
				labelStyle : 'visibility:hidden;font-weight:bold;'
			}, */{
				xtype : 'displayfield',
				fieldLabel : 'Taxable Wages'
			}, {
				xtype : 'displayfield',
				labelWidth : 120,
				fieldLabel : 'Non-taxable Wages'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Total Wages'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Total Deductions'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Net Amount'
			}]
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
				style : 'font-size:32px;'
			},
			items : [/*{
				xtype : 'displayfield',
				labelStyle : 'font-weight:bold;',
				value : '',
				fieldLabel : 'Wages'
			}, */{
				xtype : 'displayfield',
				name : 'taxableWages',
				reference : 'otherTaxableWages',
				renderer : Ext.util.Format.numberRenderer('00,000.00')
			}, {
				xtype : 'displayfield',
				name : 'nonTaxableWages',
				reference : 'otherNonTaxableWages',
				renderer : Ext.util.Format.numberRenderer('0,0.00')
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
				name : 'netAmount',
				reference : 'netAmountfield',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}]
		}]
	},{
		xtype : 'displayfield',
		fieldLabel : 'Employer Contributions',
		labelWidth : 200,
		labelSeparator : '',
		labelStyle : 'padding-left:10px;font-weight:bold;'
	}, {
		xtype : 'fieldset',
		border : false,
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [{
			columnWidth : 0.5,
			xtype : 'container',
			layout : {
				type : 'vbox',
				pack : 'start'
			},
			defaults : {
				labelSeparator : '',
				style : 'font-size:32px;'
			},
			items : [/*{
				xtype : 'displayfield',
				fieldLabel : 'None',
				labelStyle : 'visibility:hidden;font-weight:bold;'
			}, */{
				xtype : 'displayfield',
				fieldLabel : 'FUTA Taxable'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'FUTA W/H'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'FICA'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'MEDI'
			}]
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
				style : 'font-size:32px;'

			},
			items : [/*{
				xtype : 'displayfield',
				value : '',
				fieldLabel : ''
			}, */{
				xtype : 'displayfield',
				name : 'futaTaxableAmount',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'futaWHAmount',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'ficaWHAmount',
				reference : 'ficaWHAmount',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'mediWHAmount',
				reference : 'mediWHAmount',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}]
		}]
	}]

});