/**
 * Main's inquiry - Batch view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.batch.Batch', {
	extend : 'Ext.container.Container',
	xtype : 'inquiry-batch',
	title : 'Batch',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.mainview.inquiry.batch.BatchModel',
			'CapsPay.view.mainview.inquiry.batch.BatchController',
			'CapsPay.view.common.CustomForm' ],
	controller : 'inquiry-batch-viewctrl',
	viewModel : {
		type : 'inquiry-batch-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'batchGrid',
	formReference : 'batchForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'north',
		maxHeight : 150,
		height : '30%',
		layout : 'vbox',
		defaults : {
			// labelWidth : 100,
			width : '100%'
		},
		bodyPadding : 10,
		flex : 1,
		items : [ {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			defaults : {
				// labelWidth : 100,
				xtype : 'combo'
			},
			items : [ {
				fieldLabel : 'Client',
				anchor : '35%',
				maxWidth : 300,
				name : 'idClient'
			}, {
				fieldLabel : 'Office',
				anchor : '30%',
				margin : '0 0 0 10',
				maxWidth : 250,
				name : 'idOffice'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 100,
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 10',
				fieldLabel : 'All'
			}, {
				xtype : 'displayfield',
				labelWidth : 80,
				fieldLabel : 'From'

			}, {
				xtype : 'displayfield',
				margin : '0 0 0 10',
				fieldLabel : 'To'

			} ]
		}, {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			defaults : {
				// labelWidth : 100,
				xtype : 'combo'
			},
			items : [ {
				fieldLabel : 'Project',
				anchor : '35%',
				maxWidth : 300,
				name : 'idProject'
			}, {
				fieldLabel : 'Job Status',
				anchor : '30%',
				maxWidth : 250,
				margin : '0 0 0 10',
				valueField : 'batchStatus',
				displayField : 'batchStatusDescription',
				reference : 'batchStatusCmb',
				queryMode : 'local',
				forceSelection : true,
				listConfig : {
					minWidth : 200
				},
				bind : {
					store : '{batchStatusComboList}'
				},
				name : 'batchStatus'
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 10',
				labelWidth : 100,
				labelAlign : 'right',
				fieldLabel : 'Invoice'

			}, {
				xtype : 'checkbox',
				fieldLabel : '',
				checked : true,
				inputValue : 1,
				uncheckedValue : 0,
				name : '',
				reference : 'cbInvoice'
			}, {
				xtype : 'datefield',
				fieldLabel : '',
				bind:{
					disabled:'{cbInvoice.checked}'
				},
				anchor : '10%',
				maxWidth : 200,
				disabled: true,
				format : Helper.getDefaultDateFormat(),
				value : new Date(),
				name : ''
			}, {
				xtype : 'datefield',
				fieldLabel : '',
				bind:{
					disabled:'{cbInvoice.checked}'
				},
				anchor : '10%',
				maxWidth : 200,
				disabled: true,
				format : Helper.getDefaultDateFormat(),
				value : new Date(),
				name : ''
			} ]
		}, {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			defaults : {
			// labelWidth : 100,
			// xtype : 'customtextfield'
			},
			items : [ {
				xtype : 'customtextfield',
				fieldLabel : 'Invoice #',
				anchor : '25%',
				maxWidth : 220,
				name : 'invoiceNum'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 210,
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'tbspacer',
				width : 100
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 10',
				labelWidth : 100,
				labelAlign : 'right',
				fieldLabel : 'Batch Created'

			}, {
				xtype : 'checkbox',
				fieldLabel : '',
				checked : true,
				inputValue : 1,
				uncheckedValue : 0,
				name : '',
				reference : 'cbBatchCreated'
			}, {
				xtype : 'datefield',
				fieldLabel : '',
				bind:{
					disabled:'{cbBatchCreated.checked}'
				},
				anchor : '10%',
				maxWidth : 200,
				disabled: true,
				format : Helper.getDefaultDateFormat(),
				value : new Date(),
				name : ''
			}, {
				xtype : 'datefield',
				fieldLabel : '',
				bind:{
					disabled:'{cbBatchCreated.checked}'
				},
				anchor : '10%',
				maxWidth : 200,
				disabled: true,
				format : Helper.getDefaultDateFormat(),
				value : new Date(),
				name : ''
			} ]
		},
		{
			xtype : 'fieldcontainer',
			layout : 'hbox',
			defaults : {
			// labelWidth : 100,
			// xtype : 'customtextfield'
			},
			items : [ {
				xtype : 'customtextfield',
				fieldLabel : 'Batch #',
				anchor : '25%',
				maxWidth : 220,
				name : 'idBatch'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 210,
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'tbspacer',
				width : 100
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 10',
				labelWidth : 100,
				labelAlign : 'right',
				fieldLabel : 'Due'

			}, {
				xtype : 'checkbox',
				fieldLabel : '',
				checked : true,
				inputValue : 1,
				uncheckedValue : 0,
				name : '',
				reference : 'cbDue'
			}, {
				xtype : 'datefield',
				fieldLabel : '',
				bind:{
					disabled:'{cbDue.checked}'
				},
				anchor : '10%',
				maxWidth : 200,
				disabled: true,
				format : Helper.getDefaultDateFormat(),
				value : new Date(),
				name : ''
			}, {
				xtype : 'datefield',
				fieldLabel : '',
				bind:{
					disabled:'{cbDue.checked}'
				},
				anchor : '10%',
				maxWidth : 200,
				disabled: true,
				format : Helper.getDefaultDateFormat(),
				value : new Date(),
				name : ''
			} ]
		}
		]
	}, {
		xtype : 'customgrid',
		region : 'center',
		reference : 'batchGrid',
		enablePaging : {
			storeName : '{batchList}',
		},
		tbar : [ {
			xtype : 'button',
			text : 'Search',
			listeners : {
				click : 'onSearchBtnClick'
			}
		}, {
			xtype : 'button',
			text : 'Clear',
			listeners : {
				click : 'onClearBtnClick'
			}
		}, {
			xtype : 'button',
			text : 'CSV',
			listeners : {
				click : 'onCSVBtnClick'
			}
		}, '-' ],
		
		dockedItems:[{
			xtype : 'toolbar',
			dock:'bottom',
			layout : 'hbox',
			style:'background-color:white;',
			padding : '5 0 0 0',
			// anchor : '80%',
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Total Payrolled'
			}, {
				xtype : 'tbspacer',
				width : 5
			}, {
				xtype : 'displayfield',
				name : ''
			}, {
				xtype : 'tbspacer',
				width : 50
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Total Invoiced'
			}, {
				xtype : 'tbspacer',
				width : 5
			}, {
				xtype : 'displayfield',
				fieldLabel : '',
				name : ''
			},{
				xtype : 'tbspacer',
				width : 50
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Total Paid'
			}, {
				xtype : 'tbspacer',
				width : 5
			}, {
				xtype : 'displayfield',
				fieldLabel : '',
				name : ''
			} ]
		}],
		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'Idpay Card Gross',
			dataIndex : 'id',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'Project',
			dataIndex : 'projectName',
			 flex : 1,
			minWidth : 200
		}, {
			text : 'Batch',
			dataIndex : 'idBatch',
			// flex : 1,
			minWidth : 40
		}, {
			text : 'Batch Status',
			dataIndex : 'batchStatus',
			// flex : 1,
			minWidth : 80
		},{
			text : 'Batch Created',
			dataIndex : 'batchCreated',
			// flex : 1,
			minWidth : 100
		},{
			text : 'Invoice Date',
			dataIndex : 'invoiceDate',
			// flex : 1,
			minWidth : 100,
		},{
			text : 'Due Date',
			dataIndex : 'dueDate',
			// flex : 1,
			minWidth : 80,
		}, {
			text : 'Customer Number',
			dataIndex : 'amCustomerNum',
			// flex : 1,
			minWidth : 100,
		}, {
			text : 'Invoice Number',
			dataIndex : 'invoiceNum',
			// flex : 1,
			minWidth : 100,
		},{
			text : 'P/R Total',
			dataIndex : 'prTotal',
			// flex : 1,
			minWidth : 80,
		}, {
			text : 'Invoice Total',
			dataIndex : 'invoiceTotal',
			// flex : 1,
			minWidth : 100,
		}, {
			text : 'Amount Paid',
			dataIndex : 'amountPaid',
			// flex : 1,
			minWidth : 70,
		},  {
			text : 'Client Name',
			dataIndex : 'clientName',
			 flex : 1,
			minWidth : 200,
		}, {
			text : 'Job Product',
			dataIndex : 'jobProduct',
			// flex : 1,
			minWidth : 80,
		}, {
			text : 'Production Company',
			dataIndex : 'productionCompany',
			// flex : 1,
			hidden : true,
			minWidth : 100,
		}, {
			text : 'Signatory',
			dataIndex : 'signatory',
			// flex : 1,
			minWidth : 70,
		},{
			text : 'Company',
			dataIndex : 'company',
			// flex : 1,
			hidden:true,
			minWidth : 70,
		}, {
			text : 'Taxable Wages',
			dataIndex : 'taxableWages',
			// flex : 1,
			minWidth : 90,
		}, {
			text : 'Non-Taxable Wages',
			dataIndex : 'nonTaxableWages',
			// flex : 1,
			minWidth : 110,
		}, {
			text : 'Corporate Wages',
			dataIndex : 'corporateWages',
			// flex : 1,
			minWidth : 90,
		}, {
			text : 'First Work Date',
			dataIndex : 'firstWorkDate',
			// flex : 1,
			minWidth : 100,
		},{
			text : 'Last Work Date',
			dataIndex : 'lastWorkDate',
			// flex : 1,
			minWidth : 100,
		},  ],
		bind : {
			store : '{batchList}'
		},
		flex : 1,
		split : true
	}
	]
});