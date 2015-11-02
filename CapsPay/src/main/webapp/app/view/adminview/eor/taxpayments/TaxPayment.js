/**
 * Eor - Tax Payment detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.taxpayments.TaxPayment', {
	extend : 'Ext.container.Container',
	xtype : 'eor-taxpayment',
	title : 'Tax Payments',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.eor.taxpayments.TaxPaymentModel',
			'CapsPay.view.adminview.eor.taxpayments.TaxPaymentController',
			'CapsPay.view.adminview.eor.taxpayments.TaxPaymentForm' ],
	controller : 'eor-taxpayment-viewctrl',
	viewModel : {
		type : 'eor-taxpayment-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'taxPaymentGrid',
	formReference : 'taxPaymentForm',
	// End

	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults :{
		labelSeparator : ''
	},
	items : [ {
		xtype : 'container',
		margin : 10,
		layout : 'hbox',
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			valueField : 'usState',
			displayField : 'usState',
			queryMode : 'local',
			fieldLabel : 'Fed/State',
			value : 'FED',
			name : 'state',
			labelWidth : 60,
			width:'30%',
			maxWidth:200,
			labelSeparator : '',
			name : 'usState',
			reference : 'cmbUSState',
			bind : {
				store : '{taxUSStateComboList}'
			},
			listeners : {
				change : 'populateTaxPayment'
			}
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			labelWidth : 60,
			width:'30%',
			maxWidth:200,
			labelSeparator : '',
			margin : '0 0 0 10',
			valueField : 'taxYear',
			displayField : 'taxYear',
			value : '2015',
			reference : 'taxYearCmb',
			queryMode : 'local',
			fieldLabel : 'Tax Year',
			name : 'taxYear',
			bind : {
				store : '{taxYearList}'
			},
			listeners : {
				change : 'populateTaxPayment'
			}
		}, {
			xtype : 'fieldcontainer',
			defaultType : 'radiofield',
			width:'60%',
			defaults : {
				//flex : 1,
				maxWidth:40,
				margin : '0 0 0 10'
			},
			layout : 'hbox',
			items : [ {
				boxLabel : 'YTD',
				name : 'taxCalPeriod',
				checked : true,
				inputValue : 1,
				id : 'ytdCalculation',
				reference : 'ytdCalculation',
				listeners : {
					change : 'populateTaxPayment'
				}
			}, {
				xtype : 'displayfield',
				width : null,
				labelWidth : 25,
				labelSeparator : '',
				fieldLabel : 'QTR'
			}, {
				boxLabel : '1st',
				name : 'taxCalPeriod',
				inputValue : 2,
				reference : 'firstQtr',
				id : 'firstQtr',
				listeners : {
					change : 'populateTaxPayment'
				}
			}, {
				boxLabel : '2nd',
				name : 'taxCalPeriod',
				inputValue : 3,
				margin : '0 0 0 10',
				reference : 'secondQtr',
				id : 'secondQtr',
				listeners : {
					change : 'populateTaxPayment'
				}
			}, {
				boxLabel : '3rd',
				name : 'taxCalPeriod',
				inputValue : 4,
				reference : 'thirdQtr',
				id : 'thirdQtr',
				listeners : {
					change : 'populateTaxPayment'
				}
			}, {
				boxLabel : '4th',
				name : 'taxCalPeriod',
				inputValue : 5,
				reference : 'fourthQtr',
				id : 'fourthQtr',
				listeners : {
					change : 'populateTaxPayment'
				}
			} ]
		} ]
	}, {
		xtype : 'container',
		flex : 1,
		layout : {
			type : 'border',
			align : 'stretch',
			pack : 'start'
		},
		items : [ {
			xtype : 'customgrid',
			//this model  name property is used to add  column level filter based upon model data type
			modelName : 'CapsPay.model.eor.TaxPayment',
			selType : 'cellmodel',
			reference : 'taxPaymentGrid',
			selModel: {
	            selType: 'checkboxmodel',
	            minWidth : 20
	        },
		    plugins: [
		        Ext.create('Ext.grid.plugin.CellEditing', {
		            clicksToEdit: 1
		        })
		    ],
			columns : [ {
				text : 'IdTax Payment',
				minWidth : 100,
				hidden : true,
				dataIndex : 'taxPaymentId'
			}, {
				text : 'IdTax Type',
				minWidth : 100,
				hidden : true,
				dataIndex : 'taxTypeId'
			}, {
				text : 'State',
				minWidth : 100,
				hidden : true,
				dataIndex : 'state'
			}, {
				text : 'Tax Type',
				minWidth : 200,
				dataIndex : 'taxType'
			}, {
				text : 'Description',
				minWidth : 300,
				flex : 1,
				dataIndex : 'description'
			}, {
				text : 'MasterTax Code',
				minWidth : 150,
				dataIndex : 'masterTaxCode'
			}, {
				text : 'From Pay Year Month',
				minWidth : 200,
				hidden : true,
				dataIndex : 'fromPayYearMonth'
			}, {
				text : 'To Pay Year Month',
				minWidth : 200,
				hidden : true,
				dataIndex : 'toPayYearMonth'
			}, {
				text : 'Calculated On',
				minWidth : 200,
				dataIndex : 'calculatedOn'
			}, {
				text : 'Tax Withheld',
				minWidth : 200,
				dataIndex : 'taxWithheld'
			}, {
				text : 'Tax Paid',
				minWidth : 150,
				dataIndex : 'taxPaid'
			}, {
				text : 'Tax To Pay',
				minWidth : 200,
				dataIndex : 'taxDue',
				field: {
	                xtype: 'numberfield',
	                allowBlank: false
	            }
			} ],
			region : 'center',
			bind : {
				store : '{taxPaymentList}'
			},
			flex : 1,
			split : true
		}, {
			xtype : 'eor-taxpaymentform',
			url : 'taxPaymentController/saveOrUpdateTaxPayment',
			region : 'south',
			flex : 3,
			split : true,
			collapsible : true,
			hideCollapseTool : true,
			header : false,
			permissionType : 'PrTaxPayment',
			reference : 'taxPaymentForm'
		}

		],
		listeners:{
			afterrender:'populateTaxPayment'
		}
	} ]

});