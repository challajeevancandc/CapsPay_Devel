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
			'CapsPay.view.common.CustomGrid' ],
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
		modelName :'CapsPay.model.inquiry.Batch',
		xtype : 'form',
		// xtype : 'container',
		reference : 'batchsearchForm',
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
			modelName :'CapsPay.model.inquiry.Batch',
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
					selectOnFocus : true,
					fieldLabel : 'Client',
					width : '100%',
					//maxWidth : 330,
					valueField : 'clientId',
					displayField : 'clientName',
					queryMode : 'local',
					forceSelection : true,
					itemId : 'clientCombo',
					reference : 'clientCombo',
					listConfig : {
						minWidth : 200
					},
					bind : {
						store : '{clientComboList}'
					},
					name : 'clientId',
					listeners : {
						select : 'onClientSelect',
						specialkey : 'onClientEnter'
					}
				}, {
					xtype : 'combo',
					fieldLabel : 'Project',
					width : '100%',
					valueField : 'projectId',
					displayField : 'projectName',
					queryMode : 'local',
					reference : 'projectCombo',
					listConfig : {
						minWidth : 200
					},
					bind : {
						store : '{projectComboList}'
					},
					name : 'projectId',
					listeners : {
						select : 'onProjectSelect'
					}
				}, {
					xtype : 'numberfield',
					fieldLabel : 'Invoice #',
					hideTrigger : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					vtype : 'number',
					reference : 'invoiceNumber',
					width : '100%',
					maxWidth : 220,
					name : 'invoiceNumber',
					listeners : {
						specialkey : 'onEnterClick'
					}
				}, {
					xtype : 'numberfield',
					fieldLabel : 'Batch #',
					width : '100%',
					hideTrigger : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					reference : 'batch',
					vtype : 'number',
					maxWidth : 220,
					name : 'batchId',
					listeners : {
						specialkey : 'onEnterClick'
					}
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
					valueField : 'officeId',
					displayField : 'processCenterName',
					queryMode : 'local',
					reference : 'batchInquiryOfficeCombo',
					maxWidth : 250,
					listConfig : {
						minWidth : 200
					},
					bind : {
						store : '{OfficeComboList}'
					},
					name : 'officeId',
					listeners : {
						select : 'onOfficeSelect'
					}
				}, {
					xtype : 'combo',
					fieldLabel : 'Job Status',
					width : '100%',
					maxWidth : 250,
					valueField : 'batchStatus',
					displayField : 'batchStatusDescription',
					reference : 'batchStatusCmb',
					queryMode : 'local',
					listConfig : {
						minWidth : 200
					},
					bind : {
						store : '{batchStatusComboList}'
					},
					name : 'batchStatus',
					listeners : {
						select : 'onStatusSelect'
					}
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
				cls : 'fieldContainerCls tbLblCls',
				layout : 'hbox',
				labelSeparator : '',
				items : [ {
					xtype : 'checkbox',
					width : 20,
					inputValue : 1,
					uncheckedValue : 0,
					checked : true,
					name : 'allInvoice',
					fieldLabel : 'All',
					
					cls : 'tbLblCls',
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
					name : 'invoiceDateFrom',
					listeners : {
						specialkey : 'onEnterClick'
					}
				}, {
					xtype : 'datefield',
					bind : {
						disabled : '{cbInvoice.checked}'
					},
					disabled : true,
					maxWidth : 100,
					fieldLabel : 'To',
					labelAlign : 'top',
					//cls : 'tbLblCls',
					labelSeparator : '',
					format : Helper.getDefaultDateFormat(),
					//value : new Date(),
					padding : '0 0 0 10',
					reference : 'toInvoiceDate',
					name : 'invoiceDateTo',
					listeners : {
						specialkey : 'onEnterClick'
					}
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
					name : 'allTrans',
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
					/*fieldLabel : 'From',*/
					//cls : 'tbLblCls',
					labelSeparator : '',
					labelAlign : 'top',
					format : Helper.getDefaultDateFormat(),
					//value : new Date(),
					reference : 'fromBatchCreatedDate',
					name : 'transDateFrom',
					listeners : {
						specialkey : 'onEnterClick'
					}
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
					name : 'transDateTo',
					listeners : {
						specialkey : 'onEnterClick'
					}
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
					name : 'allDue',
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
					name : 'dueDateFrom',
					listeners : {
						specialkey : 'onEnterClick'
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
					padding : '0 0 0 10',
					reference : 'toDueDate',
					name : 'dueDateTo',
					listeners : {
							specialkey : 'onEnterClick'
					}
				} ]
			} ]
		} ],
		listeners : {
			afterrender : 'onBatchInquiryViewRender'
		}
	},
	

	{
		xtype : 'grid',
		region : 'center',
		viewConfig : {
		
			// based upon adjustment change the row color of grid row
			getRowClass :function(record, rowIndex, rowParams, store) {
		
				if (record.get('batchStatus') == 'Processed' || record.get('batchStatus') == 'Sent to GL') {
					return 'bw-grid-cp';
				}
				
				if (record.get('isAdjustment') === 1) {
					if (record.get('isCheckNumbersAssigned') === 1) {
						return 'bw-grid-adjustment-cp';
					} else {
						return 'bw-grid-adjustment';
					}
				} else {
					if (record.get('isCheckNumbersAssigned') === 1) {
						return 'bw-grid-open';
					} else {
						return 'bw-grid-open';
					}
				}
		}
		},
		reference : 'batchGrid',
		/*enablePaging : {
			storeName : '{batchInquiryList}'
		},*/
		 bbar: Ext.create('Ext.PagingToolbar', {
			 bind:{
					store:'{batchInquiryList}'
				},
	            displayInfo : true,
				displayMsg : 'Displaying records {0} - {1} of {2}',
				emptyMsg : "No records to display"
	    }),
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
				reference : 'dspTotalPayroll',
				labelStyle : 'font-weight : bold',
				labelWidth : 95,
				value : '0.00',
				//renderer : Ext.util.Format.numberRenderer('0,000.00'),
				fieldLabel : 'Total Payrolled'
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 20',
				reference : 'dspTotalInvoice',
				labelStyle : 'font-weight : bold',
				labelWidth : 90,
				value : '0.00',
				//renderer : Ext.util.Format.numberRenderer('0,000.00'),
				fieldLabel : 'Total Invoiced'
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 20',
				reference : 'dspTotalPaid',
				value : '0.00',
				//renderer : Ext.util.Format.numberRenderer('00,000.00'),
				labelWidth : 65,
				labelStyle : 'font-weight : bold',
				fieldLabel : 'Total Paid'
			} ]
		} ],
		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'Project',
			dataIndex : 'projectName',
			flex : 1,
			minWidth : 200
		}, {
			text : 'Batch',
			dataIndex : 'batchId',
			// flex : 1,
			minWidth : 40
		}, {
			text : 'Batch Status',
			dataIndex : 'batchStatus',
			// flex : 1,
			minWidth : 80
		}, {
			text : 'Batch Created',
			dataIndex : 'batchCreatedDate',
			// flex : 1,
			minWidth : 120
		}, {
			text : 'Invoice Date',
			dataIndex : 'invoiceDateFrom',
			// flex : 1,
			minWidth : 100
		}, {
			text : 'Due Date',
			dataIndex : 'dueDateFrom',
			// flex : 1,
			minWidth : 80
		}, {
			text : 'Customer Number',
			dataIndex : 'customerNumber',
			// flex : 1,
			minWidth : 150
		}, {
			text : 'Invoice Number',
			dataIndex : 'invoiceNumber',
			// flex : 1,
			minWidth : 150
		}, {
			text : 'P/R Total',
			dataIndex : 'prTotal',
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			minWidth : 80
		}, {
			text : 'Invoice Total',
			dataIndex : 'invoiceTotal',
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			minWidth : 100
		}, /*{
			text : 'Amount Paid',
			dataIndex : 'amountPaid',
			// flex : 1,
			minWidth : 70
		},*/ {
			text : 'Client Name',
			dataIndex : 'clientName',
			flex : 1,
			minWidth : 200
		}, {
			text : 'Job Product',
			dataIndex : 'jobProduct',
			// flex : 1,
			minWidth : 80
		},/* {
			text : 'Production Company',
			dataIndex : 'productionCompany',
			// flex : 1,
			hidden : true,
			minWidth : 100
		}, {
			text : 'Signatory',
			dataIndex : 'signatory',
			// flex : 1,
			minWidth : 70
		}, {
			text : 'Company',
			dataIndex : 'company',
			// flex : 1,
			hidden : true,
			minWidth : 70
		},*/ {
			text : 'Taxable Wages',
			dataIndex : 'taxableWages',
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			minWidth : 120
		}, {
			text : 'Non-Taxable Wages',
			dataIndex : 'nonTaxableWages',
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			minWidth : 150
		}, {
			text : 'Corporate Wages',
			dataIndex : 'corporateWages',
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			minWidth : 140
		}, {
			text : 'First Work Date',
			dataIndex : 'firstWorkDate',
			// flex : 1,
			minWidth : 140
		}, {
			text : 'Last Work Date',
			dataIndex : 'lastWorkDate',
			// flex : 1,
			minWidth : 140
		} ],
		bind : {
			store : '{batchInquiryList}'
		},
		flex : 1,
		split : true,
		listeners : {
			itemdblclick : 'openTimeCardDetail'
		}
	} ]
});