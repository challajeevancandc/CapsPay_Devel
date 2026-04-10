/**
 * Main's inquiry - Payroll History's federal view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.inquiry.payrollhistory.Federal', {
	extend : 'Ext.form.Panel',
	xtype : 'inquiry-payrollhistory-federal',
	items : [{
		xtype : 'fieldset',
		title : 'Federal',
		border : false,
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [{
			columnWidth : 0.7,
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
				fieldLabel : 'Fed Taxable'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Fed W/H'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'FICA Taxable'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'FICA W/H'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'MEDI Taxable'
			},{
				xtype : 'displayfield',
				fieldLabel : 'MEDI W/H'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'MEDI2 W/H'
			},{
				xtype : 'displayfield',
				fieldLabel : 'Total Fed'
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
				labelStyle : 'font-weight:bold;',
				value : '',
				fieldLabel : ''
			},*/ {
				xtype : 'displayfield',
				name : 'federalTaxableAmount',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'federalWHAmount',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'ficaTaxableAmount',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'ficaWHAmount',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'mediTaxableAmount',
				renderer : Ext.util.Format.numberRenderer('0.00')
			},  {
				xtype : 'displayfield',
				name : 'mediWHAmount',
				renderer : Ext.util.Format.numberRenderer('0.00')
			},{
				xtype : 'displayfield',
				name : 'medi2WHAmount',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				name : 'totalFederal',
				reference : 'federalTotal',
				renderer : Ext.util.Format.numberRenderer('0.00')
			}]
		}]
	},
        // CPY-3934: Canada Federal Tax Section
        {
            xtype : 'fieldset',
            title : 'Canada Federal',
            border : false,
            layout : {
                type : 'column',
                pack : 'start'
            },
            items : [{
                columnWidth : 0.7,
                xtype : 'container',
                layout : {
                    type : 'vbox',
                    pack : 'start'
                },
                defaults : {
                    labelSeparator : '',
                    style : 'font-size:32px;'
                },
                items : [{
                    xtype : 'displayfield',
                    fieldLabel : 'Canada Fed Taxable'
                }, {
                    xtype : 'displayfield',
                    fieldLabel : 'Canada Fed W/H'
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
                items : [{
                    xtype : 'displayfield',
                    name : 'canadaFederalTaxableAmount',
                    reference : 'canadaFederalTaxableAmount',
                    renderer : Ext.util.Format.numberRenderer('0.00')
                }, {
                    xtype : 'displayfield',
                    name : 'canadaFederalWHAmount',
                    reference : 'canadaFederalWHAmount',
                    renderer : Ext.util.Format.numberRenderer('0.00')
                }]
            }]
        }
    /*, {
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
			columnWidth : 0.7,
			xtype : 'container',
			layout : {
				type : 'vbox',
				pack : 'start'
			},
			defaults : {
				labelSeparator : '',
				style : 'font-size:32px;'
			},
			items : [{
				xtype : 'displayfield',
				fieldLabel : 'None',
				labelStyle : 'visibility:hidden;font-weight:bold;'
			}, {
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
			items : [{
				xtype : 'displayfield',
				value : '',
				fieldLabel : ''
			}, {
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
	}*/]

});