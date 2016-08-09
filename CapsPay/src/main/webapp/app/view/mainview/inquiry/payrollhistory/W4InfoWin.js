/**
 * Main's inquiry - Payroll History's w4 info view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.mainview.inquiry.payrollhistory.W4InfoWin', {
	extend : 'Ext.window.Window',
	modal : true,
	autoShow : true,
	width : 750,
	height : 300,
	title : 'W4 Info',
	layout : 'fit',
	items : [ {
		xtype : 'form',
		reference : 'w4InfoForm',
		itemId : 'w4InfoItemId',
		bodyPadding : 5,
		layout : {
			type : 'vbox',
			align : 'stretch',
			pack : 'start'
		},
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Name',
			itemId : 'nameItemId',
			name : 'name'

		}, {
			xtype : 'displayfield',
			fieldLabel : 'Marital Status',
			name : 'maritalStatus',
			renderer : function(value) {
				if(value == '1') {
					value = 'Married'; 
				}
				else {
					value = 'Single'; 
				}
				return value;
			}
		}, {
			xtype : 'container',
			layout : 'column',
			items : [ {
				columnWidth : 0.33,
				xtype : 'container',
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Federal',
					labelSeparator : '',
					labelStyle : 'font-weight:bold;'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Allowances',
					name : 'federalAllowances'
				}, {
					xtype : 'displayfield',
					fieldLabel : "Addt'l W/H",
					name : 'federalAdditionalWh'
				} ]
			}, {
				columnWidth : 0.33,
				xtype : 'container',
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'State',
					labelSeparator : '',
					labelStyle : 'font-weight:bold;'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Tax State',
					name : 'stateTaxState'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'SUTA State',
					name : 'suiState'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Allowances',
					name : 'stateAllowances'
				}, {
					xtype : 'displayfield',
					fieldLabel : "Addt'l W/H",
					name : 'stateAdditionalWh'
				} ]
			}, {
				columnWidth : 0.34,
				xtype : 'container',
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Local',
					labelSeparator : '',
					labelStyle : 'font-weight:bold;'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Tax State',
					name : 'suiState'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Local Code',
					name : 'suiState'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Allowances',
					name : 'localAllowances'
				}, {
					xtype : 'displayfield',
					fieldLabel : "Addt'l W/H",
					name : 'localAdditionalWh'
				}

				]
			} ]
		}

		]
	} ]
});