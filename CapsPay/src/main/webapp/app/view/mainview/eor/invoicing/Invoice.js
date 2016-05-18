/**
 * Main -> EOR - Invoice detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.Invoice', {
	extend : 'Ext.container.Container',
	xtype : 'main-eor-invoice',
	title : 'Invoicing',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.mainview.eor.invoicing.InvoiceController',
			'CapsPay.view.mainview.eor.invoicing.InvoiceModel',
			'CapsPay.view.mainview.eor.invoicing.InvoiceForm',
			'CapsPay.view.common.CustomGrid' ],
	controller : 'main-eor-invoice-viewctrl',
	viewModel : {
		type : 'main-eor-invoice-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'invoiceGroupListGrid',
	formReference : 'invoiceGroupForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		viewConfig : {
			// based upon adjustment change the row color of grid row
			getRowClass :function(record, rowIndex, rowParams, store) {

				if (record.get('isAdjustment') === 1)
					{
					if(record.get('isChecksPrinted') === 1){
						if(record.get('isOnHold') === 1){
							return 'bw-grid-adjustment-cpoh';
						}else{
							return 'bw-grid-adjustment-cp';
						}
					}else{
						return 'bw-grid-adjustment';
					}
					}
				else{
					if(record.get('isChecksPrinted') === 1){
						if(record.get('isOnHold') === 1){
							return 'bw-grid-cpoh';
						}else{
							return 'bw-grid-cp';
						}
					}else{
						return 'bw-grid-open';
					}
				}
			}
		},
		reference : 'invoiceGroupListGrid',
		titleText : 'Finalized Invoice Groups',
		enableGridFilter : false,
		dockedItems : [ {
			xtype : 'form',
			border : false,
			bodyPadding : 5,
			dock : 'top',
			layout : 'column',
			reference : 'panelInvoiceSearch',
			bodyStyle : 'background:none !important;',
			defaults : {
				margin : '0 0 0 5',
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch',
					pack : 'start'
				}
			},
			items : [ {
				columnWidth : .20,
				maxWidth : 240,
				defaults : {
					labelWidth : 55,
					labelSeparator : ''
				},
				items : [ {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Office',
					valueField : 'officeId',
					displayField : 'processCenterName',
					forceSelection : true,
					listConfig : {
						minWidth : 200
					},
					queryMode : 'local',
					bind : {
						store : '{invoiceOfficeComboList}'
					},
					reference : 'cmbInvoiceOffice',
					listeners : {
						select : 'onInvoiceOfficeSelect'
					},
					name : 'officeId'
				}, {
					xtype : 'fieldcontainer',
					layout : {
						type : 'hbox',
						align : 'stretch',
						pack : 'start'
					},
					defaults : {
						inputValue : 1,
						labelWidth : 60,
						labelSeparator : '',
						uncheckedValue : 0
					},
					items : [ 	{
						xtype : 'checkbox',
						fieldLabel : 'All Users',
						width : 120,
						reference : 'invoiceAllUsers',
						name : 'isFromAllUsers',
						listeners : {
							change : 'onInvoiceAllUsersSelect'
						}
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Active',
						reference : 'cbActive',
						name : 'showActive',
						checked : true,
						labelWidth : 50,
						flex : 1,
						listeners : {
							change : 'onInvoiceActiveSelect'
						}
					} ]

				} ]
			},	{
				columnWidth : .10,
				maxWidth : 85,
				defaults : {
					inputValue : 1,
					uncheckedValue : 0,
					labelWidth : 65,
					labelSeparator : '',
					checked : false
				},
				items : [ {
					xtype : 'checkbox',
					fieldLabel : 'All Clients',
					reference : 'cbInvoiceAllClients',
					name : 'isFromAllClients',
					listeners : {
						change : 'onInvoiceAllClientsSelect'
					}
				}, {
					xtype : 'checkbox',
					fieldLabel : 'All Projects',
					reference : 'cbInvoiceAllProjects',
					name : 'isFromAllProjects',
					listeners : {
						change : 'onInvoiceAllProjectsSelect'
					}
				} ]
			}, {
				columnWidth : .15,
				maxWidth : 180,
				defaults : {
					labelWidth : 60,
					labelSeparator : ''
				},
				items : [ {
					xtype : 'numberfield',
					fieldLabel : 'Batch #',
					reference : 'batch',
					minValue : 0, // prevents
					// negative
					// numbers
					// Remove spinner buttons,
					// and arrow key and mouse
					// wheel listeners
					hideTrigger : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					name : 'batchId',
					listeners : {
						specialkey : 'onEnterClick'
					}
				},	{
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'BatchType',
						valueField : 'batchType',
						displayField : 'batchTypeName',
						reference : 'batchType',
						/*forceSelection : true,*/
						listConfig : {
							minWidth : 100
						},
						queryMode : 'local',
						bind : {
							store : '{batchTypesList}'
						},
						/*reference : 'cmbInvoiceOffice',
						listeners : {
							select : 'onInvoiceOfficeSelect'
						},*/
						name : 'batchType'
				} ]
				
			}, {
				columnWidth : .15,
				maxWidth : 170,
				defaults : {
					labelWidth : 55,
					labelSeparator : ''
				},
				items : [ {
					xtype : 'numberfield',
					fieldLabel : 'Invoice #',
					reference : 'invoiceNumber',
					minValue : 0, // prevents
					// negative
					// numbers
					// Remove spinner buttons,
					// and arrow key and mouse
					// wheel listeners
					hideTrigger : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					name : 'invoiceNumber',
					listeners : {
						specialkey : 'onEnterClick'
					}
				} ,{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Status',
					valueField : 'status',
					reference : 'statusCombo',
					displayField : 'statusName',
					/*forceSelection : true,*/
					listConfig : {
						minWidth : 100
					},
					queryMode : 'local',
					bind : {
						store : '{statusList}'
					},
					/*reference : 'cmbInvoiceOffice',
					listeners : {
						select : 'onInvoiceOfficeSelect'
					},*/
					name : 'status'
			}]
			}, {
				columnWidth : .15,
				maxWidth : 150,
				defaults : {
					labelWidth : 55,
					labelSeparator : ''
				},
				items : [ {
					xtype : 'numberfield',
					fieldLabel : 'Inv Grp #',
					reference : 'invoiceGroup',
					minValue : 0, // prevents
					// negative
					// numbers
					// Remove spinner buttons,
					// and arrow key and mouse
					// wheel listeners
					hideTrigger : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					name : 'invoiceGroupId',
					listeners : {
						specialkey : 'onEnterClick'
					}
				} ]
			}, {
				columnWidth : .18,
				maxWidth : 210,
				defaults : {
					labelWidth : 85,
					labelSeparator : ''
				},
				items : [ {
					xtype : 'datefield',
					fieldLabel : 'From Pay Date',
					reference : 'fromPayDate',
					format : Helper.getDefaultDateFormat(), // 'm/d/Y'
					name : 'fromPayDate',
					/*value : new Date(),*/
					reference : 'fromPayDate'
				}, {
					xtype : 'datefield',
					fieldLabel : 'To Pay Date',
					reference : 'toPayDate',
					format : Helper.getDefaultDateFormat(),
					name : 'toPayDate',
					/*value : new Date(),*/
					reference : 'toPayDate'
				} ]
			}, {
				columnWidth : .07,
				maxWidth : 70,
				layout : {
					type : 'vbox',
					pack : 'start'
				},
				items : [ {
					xtype : 'button',
					text : 'Search',
					handler : 'onInvoiceSearchBtnClick'
				}
				/*, {
					xtype : 'button',
					margin : '5 0 0 0',
					text : 'Clear Filter',
					iconCls : 'clearFilter-icon',
					iconAlign : 'left',
					scale : 'small',
					handler : 'onInvoiceClearFilterBtnClick'
				}*/
				]
			} ]
		} ],
		selType : 'checkboxmodel', // for checkbox selection model
		// for paging
		enablePaging : {
			storeName : '{invoiceList}'
		},
		/* dockedItems: [{
		        xtype: 'pagingtoolbar',
		        bind : {
		        	store: '{invoiceList}'
		        },
		        dock: 'bottom',
		        displayInfo: true
		    }],*/
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'Update Count',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Office',
			minWidth : 100,
			hidden : false,
			dataIndex : 'officeName'
		}, {
			text : 'Client',
			minWidth : 200,
			flex : 1,
			hidden : false,
			dataIndex : 'clientName'
		}, {
			text : 'ClientId',
			minWidth : 100,
			hidden : true,
			dataIndex : 'clientId'
		}, {
			text : 'Project',
			minWidth : 200,
			hidden : false,
			dataIndex : 'projectName'
		}, {
			text : 'ProjectId',
			minWidth : 120,
			hidden : true,
			dataIndex : 'projectId'
		}, {
			text : 'Inv Grp',
			minWidth : 120,
			hidden : false,
			dataIndex : 'invoiceGroupId'
		}, {
			text : 'Invoice Numbers',
			minWidth : 120,
			hidden : false,
			dataIndex : 'invoiceList'
		}, {
			text : 'Batches',
			minWidth : 120,
			hidden : false,
			dataIndex : 'batchList'
		}, {
			text : 'Status',
			minWidth : 120,
			hidden : false,
			dataIndex : 'invoiceGroupStatus',
			renderer : this.renderInvoiceGroupStatus
		}, {
			text : 'Due Date',
			minWidth : 100,
			hidden : false,
			dataIndex : 'dueDate'
		}, {
			text : 'Pay Date',
			minWidth : 100,
			hidden : false,
			dataIndex : 'payDate'
		}, {
			text : 'Invoices',
			minWidth : 200,
			hidden : false,
			dataIndex : 'numberOfInvoices'
		}, {
			text : 'Timecards',
			minWidth : 100,
			hidden : false,
			dataIndex : 'numberOfTimecards'
		}, {
			text : 'Checks',
			minWidth : 100,
			hidden : false,
			dataIndex : 'checksCount',
			renderer : function(value, metaData){
				metaData.tdStyle = "color : black !important";
				return value;
			}
		},
		{
			text : 'Notes',
			minWidth : 100,
			hidden : (Helper.isClientUser() ? true : false),
			hidden : true,
			dataIndex : 'notes'
		}, {
			text : 'OfficeId',
			minWidth : 80,
			hidden : true,
			dataIndex : 'officeId'
		},
		 {
			text : 'Bank',
			minWidth : 80,
			hidden : false,
			dataIndex : 'bankNumber'
		},
		 {
			text : 'FromCheckNum',
			minWidth : 80,
			hidden : false,
			dataIndex : 'fromCheckNumber'
		},
		 {
			text : 'ToCheckNum',
			minWidth : 80,
			hidden : false,
			dataIndex : 'toCheckNumber'
		},
		{
			text : 'Total Amount',
			minWidth : 80,
			hidden : false,
			align : 'right',
			dataIndex : 'netAmount',
			renderer : function(value, metaData){
				metaData.tdStyle = "color : black !important";
				return value;
			}
		},
		{
			text : 'Invoice Total',
			minWidth : 80,
			hidden : false,
			align : 'right',
			dataIndex : 'invoiceTotal',
			renderer : function(value, metaData){
				metaData.tdStyle = "color : black !important";
				return value;
			}
		},
		{
			text : 'User',
			minWidth : 100,
			hidden : false,
			dataIndex : 'userId'
		}, {
			text : 'Check Numbers Assigned',
			minWidth : 120,
			hidden : true,
			dataIndex : 'isCheckNumbersAssigned'
		},
		 {
			text : 'Checks Printed',
			minWidth : 120,
			hidden : false,
			dataIndex : 'isChecksPrinted',
			renderer : function(value, metaData){
				metaData.tdStyle = "color : black !important";
				return value;
			}
		},
		 {
			text : 'Sent To Accounting',
			minWidth : 120,
			hidden : true,
			dataIndex : 'isSentToAccounting'
		},
		{
			text : 'Adjustment',
			minWidth : 120,
			hidden : true,
			dataIndex : 'isAdjustment'
		},
		{
			text : 'Check Reissue',
			minWidth : 120,
			hidden : true,
			dataIndex : 'isCheckReIssue'
		},{
			text : 'Errors',
			minWidth : 100,
			hidden : false,
			dataIndex : 'errors'
		}, {
			text : 'Warnings',
			minWidth : 100,
			hidden : false,
			dataIndex : 'warnings'
		},{
			text : 'On-Hold',
			minWidth : 80,
			hidden : true,
			dataIndex : 'isOnHold'
		}
		,{
			text : 'IsExecutivePay',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isExecutivePay'
		}],
		bind : {
			store : '{invoiceList}'
		},
		flex : 3
		/*,
		listeners : {
			selectionchange : 'onInvoiceGroupSelection'
		}*/
	}, {
		xtype : 'main-eor-invoiceform',
		dockedItems : [ {
			xtype : 'toolbar',
			dock : 'top',
			enableOverflow : true,
			reference : 'invoiceBottomToolbar',
			items : [ {
				xtype : 'button',
				text : 'Clear',
				handler : 'onClearBtnClick'
			},
			 {
				xtype : 'button',
				text : 'UnFinalize',
				reference : 'btnUnFinalize',
				/*hidden : !Permission.isUserAuthorized("InvoiceUnFinalize",null),*/
				handler : 'onUnFinalizeBtnClick'
			},
			 {
				xtype : 'button',
				text : 'Recalc Fees',
				reference : 'btnRecalcFees',
				hidden : (!(Permission.isUserAuthorized("Invoicing",null)) || !Permission.getIsMasterAdmin()) ? false : true,
				handler : 'onRecalcFeesBtnClick'
			},
			{
				xtype : 'button',
				text : 'Regenerate Reports',
				reference : 'btnRegenerateReports',
				hidden : (!(Permission.isUserAuthorized("Invoicing",null)) || (!Permission.getIsMasterAdmin())) ? false : true,
				handler : 'onRegenerateReportBtnClick'
			}, {
				xtype : 'button',
				text : 'Adjust Taxes',
				reference : 'btnAujustTaxes',
				hidden : Permission.isUserAuthorized("InvoiceAdjustTaxes",null),
				handler : 'onAdjustTaxesBtnClick'
			}, {
				xtype : 'button',
				text : 'Adjust Billing',
				reference : 'btnAdjustBilling',
				//hidden : !Permission.isUserAuthorized("InvoiceAdjustBilling",null),
				handler : 'onAdjustBillingBtnClick'
			}, {
				xtype : 'button',
				text : 'Display Reports',
				reference : 'btnInvoiceDisplayReports',
				handler : 'onDisplayReportBtnClick'
			}, {
				xtype : 'button',
				text : 'Print Checks',
				reference : 'btnPrintChecks',
//				hidden : (!Permission.isUserAuthorized("InvoicePrintChecks",null) || !Permission.isUserAuthorized("InvoiceReprintChecks",null)),
				handler : 'onPrintChecksBtnClick'
			}, {
				xtype : 'button',
				text : 'Print Reports',
				reference : 'btnPrintReports',
				handler : 'onPrintReportsBtnClick'
			},
			{
				xtype : 'button',
				text : 'Export Reports',
				reference : 'btnExportReports',
				handler : 'onExportReportsBtnClick'
			}, {
				xtype : 'button',
				text : 'Notes',
				reference : 'btnNotes',
				iconCls : 'note-icon',
				hidden : (!Permission.isUserAuthorized("Invoicing",null) || !Permission.getIsMasterAdmin()) ? false : true,
				handler : 'onNotesBtnClick'
			},{
				xtype : 'button',
				text : 'Hold from GL',
				reference : 'holdFromGLBtn',
				/*hidden : !Permission.isUserAuthorized("InvoiceHoldFromGL",null),*/
				handler : 'onHoldfromGLBtnClick'
			}, {
				xtype : 'button',
				text : 'Refresh List',
				iconCls : 'refresh-icon',
				handler : 'onRefreshBtnClick'
			}/*,
			{
				xtype : 'button',
				text : 'Clear Filter',
				iconCls : 'clearFilter-icon',
				iconAlign : 'left',
				scale : 'small',
				disabled : true,
				handler : 'onClearFilterBtnClick'
			}*/
			]
		} ],
		region : 'south',
		url : '',
		flex : 1,
		maxHeight : 180,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'invoiceGroupForm'
	}

	],
	listeners : {
		beforerender : 'checkPreviledgeBeforeViewRender',
		afterrender : 'populateDefaultValuesAfterViewRender'
	}
});