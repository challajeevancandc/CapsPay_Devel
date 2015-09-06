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
		xtype : 'form',
		// xtype : 'container',
		reference : 'batchForm',
		layout : 'column',
		fieldDefaults : {
			labelSeparator : ''
		},
		bodyPadding : '5 0 0 5',
		items : [ {
			columnWidth : 0.60,
			maxWidth : 650,
			layout : {
				type : 'vbox',
				align : 'stretch'
			},
			xtype : 'container',
			layout : 'column',
			items : [ {
				columnWidth : 0.60,
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [ {
					xtype : 'combo',
					fieldLabel : 'Client',
					width : '100%',
					//maxWidth : 330,
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					name : 'idClient'
				}, {
					xtype : 'combo',
					fieldLabel : 'Project',
					width : '100%',
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					name : 'idProject'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Invoice #',
					width : '100%',
					maxWidth : 220,
					name : 'invoiceNum'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Batch #',
					width : '100%',
					maxWidth : 220,
					name : 'idBatch'
				} ]

			}, {
				columnWidth : 0.40,
				xtype : 'container',
				margin : '0 0 0 10',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [ {
					xtype : 'combo',
					fieldLabel : 'Office',
					width : '100%',
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					maxWidth : 250,
					name : 'idOffice'
				}, {
					xtype : 'combo',
					fieldLabel : 'Job Status',
					width : '100%',
					maxWidth : 250,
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
				} ]

			} ]
		}, {
			columnWidth : 0.40,
			margin : '0 0 0 10',
			layout : {
				type : 'vbox',
				align : 'stretch'
			},
			xtype : 'container',
			items : [ {
				xtype : 'fieldcontainer',
				fieldLabel : 'Invoice',
				labelWidth : 100,
				cls : 'fieldContainerCls',
				layout : 'hbox',
				labelSeparator : '',
				items : [ {
					xtype : 'checkbox',
					width : 20,
					inputValue : 1,
					uncheckedValue : 0,
					checked : true,
					name : 'isInvoice',
					fieldLabel : 'All',
					//cls : 'tbLblCls',
					labelSeparator : '',
					labelAlign : 'top',
					reference : 'cbInvoice',
					listeners : {
						change : 'onInvoiceChange'
					}
				}, {
					xtype : 'datefield',
					bind : {
						disabled : '{cbInvoice.checked}'
					},
					disabled : true,
					maxWidth : 100,
					padding : '0 0 0 5',
					fieldLabel : 'From',
					//cls : 'tbLblCls',
					labelSeparator : '',
					labelAlign : 'top',
					format : Helper.getDefaultDateFormat(),
					//value : new Date(),
					reference : 'fromInvoiceDate',
					name : 'fromInvoiceDate'
				}, {
					xtype : 'datefield',
					bind : {
						disabled : '{cbInvoice.checked}'
					},
					maxWidth : 100,
					fieldLabel : 'To',
					labelAlign : 'top',
					//cls : 'tbLblCls',
					labelSeparator : '',
					disabled : true,
					format : Helper.getDefaultDateFormat(),
					//value : new Date(),
					padding : '0 0 0 10',
					reference : 'toInvoiceDate',
					name : 'toInvoiceDate'
				} ]
			}, {
				xtype : 'fieldcontainer',
				fieldLabel : 'Batch Created',
				labelWidth : 100,
				cls : 'fieldContainerCls',
				layout : 'hbox',
				labelSeparator : '',
				items : [ {
					xtype : 'checkbox',
					width : 20,
					inputValue : 1,
					uncheckedValue : 0,
					checked : true,
					name : 'isBatchCreated',
					//fieldLabel : 'All',
					//cls : 'tbLblCls',
					labelSeparator : '',
					labelAlign : 'top',
					reference : 'cbBatchCreated',
					listeners : {
						change : 'onBatchCreatedChange'
					}
				}, {
					xtype : 'datefield',
					bind : {
						disabled : '{cbBatchCreated.checked}'
					},
					disabled : true,
					maxWidth : 100,
					padding : '0 0 0 5',
					//fieldLabel : 'From',
					//cls : 'tbLblCls',
					labelSeparator : '',
					labelAlign : 'top',
					format : Helper.getDefaultDateFormat(),
					//value : new Date(),
					reference : 'fromBatchCreatedDate',
					name : 'fromBatchCreatedDate'
				}, {
					xtype : 'datefield',
					bind : {
						disabled : '{cbBatchCreated.checked}'
					},
					maxWidth : 100,
					//fieldLabel : 'To',
					labelAlign : 'top',
					//cls : 'tbLblCls',
					labelSeparator : '',
					disabled : true,
					format : Helper.getDefaultDateFormat(),
					//value : new Date(),
					padding : '0 0 0 10',
					reference : 'toBatchCreatedDate',
					name : 'toBatchCreatedDate'
				} ]
			}, {
				xtype : 'fieldcontainer',
				fieldLabel : 'Due',
				//cls : 'tbLblCls',
				labelWidth : 100,
				labelSeparator : '',
				layout : 'hbox',
				items : [ {
					xtype : 'checkbox',
					width : 20,
					inputValue : 1,
					uncheckedValue : 0,
					checked : true,
					name : 'isDue',
					labelAlign : 'top',
					reference : 'cbDue',
					listeners : {
						change : 'onDueChange'
					}
				}, {
					xtype : 'datefield',
					bind : {
						disabled : '{cbDue.checked}'
					},
					maxWidth : 100,
					disabled : true,
					format : Helper.getDefaultDateFormat(),
					//value : new Date(),
					padding : '0 0 0 5',
					reference : 'fromDueDate',
					name : 'fromDueDate'
				}, {
					xtype : 'datefield',
					bind : {
						disabled : '{cbDue.checked}'
					},
					maxWidth : 100,
					disabled : true,
					format : Helper.getDefaultDateFormat(),
					//value : new Date(),
					padding : '0 0 0 10',
					reference : 'toDueDate',
					name : 'toDueDate'
				} ]
			} ]
		} ]
	},

	{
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
		} ],

		dockedItems : [ {
			xtype : 'toolbar',
			dock : 'bottom',
			layout : 'hbox',
			style : 'background-color:white;',
			padding : '5 0 0 0',
			/*defaults:{
				labelSeparator : ''
			},*/
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Total Payrolled'
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 20',
				fieldLabel : 'Total Invoiced'
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 20',
				fieldLabel : 'Total Paid'
			} ]
		} ],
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
		}, {
			text : 'Batch Created',
			dataIndex : 'batchCreated',
			// flex : 1,
			minWidth : 120
		}, {
			text : 'Invoice Date',
			dataIndex : 'invoiceDate',
			// flex : 1,
			minWidth : 100,
		}, {
			text : 'Due Date',
			dataIndex : 'dueDate',
			// flex : 1,
			minWidth : 80,
		}, {
			text : 'Customer Number',
			dataIndex : 'amCustomerNum',
			// flex : 1,
			minWidth : 150,
		}, {
			text : 'Invoice Number',
			dataIndex : 'invoiceNum',
			// flex : 1,
			minWidth : 150,
		}, {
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
		}, {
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
		}, {
			text : 'Company',
			dataIndex : 'company',
			// flex : 1,
			hidden : true,
			minWidth : 70,
		}, {
			text : 'Taxable Wages',
			dataIndex : 'taxableWages',
			// flex : 1,
			minWidth : 120,
		}, {
			text : 'Non-Taxable Wages',
			dataIndex : 'nonTaxableWages',
			// flex : 1,
			minWidth : 150,
		}, {
			text : 'Corporate Wages',
			dataIndex : 'corporateWages',
			// flex : 1,
			minWidth : 140,
		}, {
			text : 'First Work Date',
			dataIndex : 'firstWorkDate',
			// flex : 1,
			minWidth : 140,
		}, {
			text : 'Last Work Date',
			dataIndex : 'lastWorkDate',
			// flex : 1,
			minWidth : 140,
		}, ],
		bind : {
			store : '{batchList}'
		},
		flex : 1,
		split : true
	} ]
});