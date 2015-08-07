/**
 * Main's inquiry - Payroll History's federal view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.inquiry.payrollhistory.Federal', {
	extend : 'Ext.form.Panel',
	xtype : 'inquiry-payrollhistory-federal',
	items : [ {
		xtype : 'fieldset',
		title : 'Federal',
		border : false,
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			columnWidth : 0.7,
			xtype : 'container',
			layout : {
				type : 'vbox',
				pack : 'start'
			},
			defaults : {
				labelSeparator : '',
				//style : 'font-size:10px;',
				cls:'lbl-cls'
			},
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'None',
				labelStyle : 'visibility:hidden;font-weight:bold;'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Fed Taxable',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Fed W/H',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'FICA Taxable',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'FICA W/H',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'MEDI Taxable',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'MEDI W/H',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Total Fed',
			}, {
				xtype : 'displayfield',
				fieldLabel : ''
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
				fieldLabel : ''
			}, {
				xtype : 'displayfield',
				name : 'fedTaxableAmt'
			}, {
				xtype : 'displayfield',
				name : 'fedWhAmt'
			}, {
				xtype : 'displayfield',
				name : 'ficaTaxableAmt'
			}, {
				xtype : 'displayfield',
				name : 'ficaWhAmt'
			}, {
				xtype : 'displayfield',
				name : 'mediTaxableAmt'
			}, {
				xtype : 'displayfield',
				name : 'mediWhAmt'
			}, {
				xtype : 'displayfield',
				name : 'totalFedAmt'
			}, {
				xtype : 'displayfield',
				fieldLabel : '',
				value : '',
				labelStyle : 'visibility:hidden;'
			} ]
		} ]
	}, {
		xtype : 'displayfield',
		fieldLabel:'Employer Contributions',
		labelWidth:200,
		labelSeparator:'',
		labelStyle:'padding-left:10px;font-weight:bold;'
	}, {
		xtype : 'fieldset',
		border : false,
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			columnWidth : 0.7,
			xtype : 'container',
			layout : {
				type : 'vbox',
				pack : 'start'
			},
			defaults : {
				labelSeparator : '',
				//style : 'font-size:10px;',
				cls:'lbl-cls'
			},
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'None',
				labelStyle : 'visibility:hidden;font-weight:bold;'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'FUTA Taxable',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'FUTA W/H',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'FICA',
			}, {
				xtype : 'displayfield',
				fieldLabel : 'MEDI',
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
				//labelStyle : 'font-weight:bold;',
				value : '',
				fieldLabel : ''
			}, {
				xtype : 'displayfield',
				name : 'futaTaxableAmt'
			}, {
				xtype : 'displayfield',
				name : 'futaWhAmt'
			}, {
				xtype : 'displayfield',
				name : 'ficaAmt'
			}, {
				xtype : 'displayfield',
				name : 'mediAmt'
			} ]
		} ]
	} ]

});