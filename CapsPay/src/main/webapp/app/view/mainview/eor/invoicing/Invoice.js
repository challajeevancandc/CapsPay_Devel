/**
 * Main -> EOR - Invoice detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.Invoice', {
	extend : 'Ext.container.Container',
	xtype : 'main-eor-invoice',
	title : 'Invoicing',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.eor.invoicing.InvoiceController', 'CapsPay.view.mainview.eor.invoicing.InvoiceModel', 'CapsPay.view.mainview.eor.invoicing.InvoiceForm', 'CapsPay.view.common.CustomGrid'],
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
	items : [{
		region : 'center',
		xtype : 'customgrid',
		viewConfig : {
			enableTextSelection:true,
			// based upon adjustment change the row color of grid row
			getRowClass : function(record, rowIndex, rowParams, store) {
				if (record.get('isAchDebitApproved') === 1) {
					return 'bw-grid-adjustment-cpg';
				}
				if (record.get('isAdjustment') === 1) {
					if (record.get('isChecksPrinted') === 1) {
						if (record.get('isOnHold') === 1) {
							return 'bw-grid-adjustment-cpoh';
						} else {
							return 'bw-grid-adjustment-cp';
						}
					} else if (record.get('invoiceGroupStatus') === 'Errored'){
						return 'bw-grid-open';
					} else {
						return 'bw-grid-adjustment';
					}
				} else {
					if (record.get('isChecksPrinted') === 1) {
						if (record.get('isOnHold') === 1) {
							return 'bw-grid-cpoh';
						} else {
							return 'bw-grid-cp';
						}
					} else {
						return 'bw-grid-open';
					}
				}
			}
		},
		reference : 'invoiceGroupListGrid',
		itemId : 'invoiceGroupListGridItemId',
		titleText : 'Finalized Invoice Groups',
		enableGridFilter : false,
		dockedItems : [{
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
			items : [{
				columnWidth : .20,
				maxWidth : 240,
				defaults : {
					labelWidth : 55,
					labelSeparator : ''
				},
				items : [{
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
					items : [{
						xtype : 'checkbox',
						fieldLabel : 'All Users',
						width : 120,
						reference : 'invoiceAllUsers',
						name : 'isFromAllUsers'
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Active',
						reference : 'cbActive',
						name : 'showActive',
						checked : true,
						labelWidth : 50,
						flex : 1
					}]

				}]
			}, {
				columnWidth : .10,
				maxWidth : 85,
				defaults : {
					inputValue : 1,
					uncheckedValue : 0,
					labelWidth : 65,
					labelSeparator : '',
					checked : false
				},
				items : [{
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
				}]
			}, {
				columnWidth : .15,
				maxWidth : 180,
				defaults : {
					labelWidth : 60,
					labelSeparator : ''
				},
				items : [{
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
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'BatchType',
					valueField : 'batchType',
					displayField : 'batchTypeName',
					reference : 'batchType',
					/* forceSelection : true, */
					listConfig : {
						minWidth : 100
					},
					queryMode : 'local',
					bind : {
						store : '{batchTypesList}'
					},
					/*
					 * reference : 'cmbInvoiceOffice', listeners : { select : 'onInvoiceOfficeSelect' },
					 */
					name : 'batchType'
				}]

			}, {
				columnWidth : .15,
				maxWidth : 170,
				defaults : {
					labelWidth : 55,
					labelSeparator : ''
				},
				items : [{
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
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Status',
					valueField : 'status',
					reference : 'statusCombo',
					displayField : 'statusName',
					/* forceSelection : true, */
					listConfig : {
						minWidth : 100
					},
					queryMode : 'local',
					bind : {
						store : '{statusList}'
					},
					/*
					 * reference : 'cmbInvoiceOffice', listeners : { select : 'onInvoiceOfficeSelect' },
					 */
					name : 'status'
				}]
			}, {
				columnWidth : .15,
				maxWidth : 150,
				defaults : {
					labelSeparator : ''
				},
				items : [{
					xtype : 'numberfield',
					fieldLabel : 'Inv Grp #',
					reference : 'invoiceGroup',
					labelWidth : 55,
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
				},{
					xtype : 'checkbox',
					fieldLabel : 'Show Auto',
					inputValue : 1,
					labelWidth : 65,
					uncheckedValue : 0,
					checked : false,
					reference : 'cbAutoMode',
					name : 'showAutoMode'
				}]
			}, {
				columnWidth : .18,
				maxWidth : 210,
				defaults : {
					labelWidth : 85,
					labelSeparator : ''
				},
				items : [{
					xtype : 'datefield',
					fieldLabel : 'From Pay Date',
					reference : 'fromPayDate',
					format : Helper.getDefaultDateFormat(), // 'm/d/Y'
					name : 'fromPayDate',
					/* value : new Date(), */
					reference : 'fromPayDate'
				}, {
					xtype : 'datefield',
					fieldLabel : 'To Pay Date',
					reference : 'toPayDate',
					format : Helper.getDefaultDateFormat(),
					name : 'toPayDate',
					/* value : new Date(), */
					reference : 'toPayDate'
				}]
			}, {
				columnWidth : .07,
				maxWidth : 70,
				layout : {
					type : 'vbox',
					pack : 'start'
				},
				items : [{
					xtype : 'button',
					text : 'Search',
					handler : 'onInvoiceSearchBtnClick'
				}
				/*
				 * , { xtype : 'button', margin : '5 0 0 0', text : 'Clear Filter', iconCls : 'clearFilter-icon', iconAlign : 'left', scale : 'small', handler : 'onInvoiceClearFilterBtnClick' }
				 */
				]
			}]
		}],
		// selType : 'checkboxmodel', // for checkbox selection model
		selModel : {
			selType : 'checkboxmodel',
			listeners: {
	            select: 'onSelectInvoiceGridRow'
	        }
		},
		// for paging
		enablePaging : {
			storeName : '{invoiceList}'
		},
		columns : [ /*
					 * { xtype : 'rownumberer' },
					 */{
			text : 'Update Count',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Office',
			width : 60,
			hidden : true,
			reference : 'officeNameColumn',
			dataIndex : 'officeName'
		}, {
			text : 'Client',
			minWidth : 180,
			flex : 1,
			hidden : true,
			reference : 'clientNameColumn',
			dataIndex : 'clientName'
		}, {
			text : 'ClientId',
			width : 70,
			hidden : true,
			dataIndex : 'clientId'
		}, {
			text : 'Project',
			minWidth : 180,
			hidden : true,
			reference : 'projectNameColumn',
			dataIndex : 'projectName'
		}, {
			text : 'ProjectId',
			width : 70,
			hidden : true,
			dataIndex : 'projectId'
		}, {
			text : 'Inv Grp',
			width : 70,
			hidden : false,
			dataIndex : 'invoiceGroupId'
		}, {
			text : 'Invoice Numbers',
			width : 120,
			hidden : false,
			dataIndex : 'invoiceList'
		}, {
			text : 'Batches',
			width : 70,
			hidden : false,
			dataIndex : 'batchList'
		}, {
			text : 'Coordinator',
			width : 100,
			hidden : false,
			dataIndex : 'clientCoordinatorName'
		},  {
			text : 'Status',
			width : 120,
			hidden : false,
			dataIndex : 'invoiceGroupStatus',
			renderer : this.renderInvoiceGroupStatus
		}, {
			text : 'Due Date',
			width : 85,
			hidden : false,
			dataIndex : 'dueDate'
		}, {
			text : 'Pay Date',
			width : 85,
			hidden : false,
			dataIndex : 'payDate'
		},  {
			text : 'Approval Status',
			width : 160,
			hidden : false,
			dataIndex : 'approvalStatus'
		}, {
			text : 'Check Print Date',
			width : 110,
			hidden : false,
			dataIndex : 'checkPrintDate'
		}, {
			text : 'Auto Mode',
			width : 80,
			hidden : false,
			dataIndex : 'isAutoMode'
		}, {
			text : 'Ready to Print',
			width : 100,
			hidden : true,
			dataIndex : 'isReadyToPrint'
		}, {
			text : 'DD Effective Date',
			width : 85,
			hidden : false,
			dataIndex : 'ddEffectiveDate'
		}, {
			text : 'Invoices',
			width : 70,
			hidden : false,
			dataIndex : 'numberOfInvoices'
		}, {
			text : 'Timecards',
			width : 80,
			hidden : false,
			dataIndex : 'numberOfTimecards'
		}, {
			text : 'Checks',
			width : 70,
			hidden : false,
			dataIndex : 'checksCount',
			renderer : function(value, metaData) {
				metaData.tdStyle = "color : black !important";
				return value;
			}
		}, {
			text : 'Notes',
			width : 60,
			hidden : (Helper.isClientUser() ? true : false),
			hidden : true,
			dataIndex : 'notes'
		}, {
			text : 'OfficeId',
			width : 80,
			hidden : true,
			dataIndex : 'officeId'
		}, {
			text : 'Bank',
			width : 80,
			hidden : false,
			dataIndex : 'bankNumber'
		}, {
			text : 'FromCheckNum',
			width : 90,
			hidden : false,
			dataIndex : 'fromCheckNumber'
		}, {
			text : 'ToCheckNum',
			width : 90,
			hidden : false,
			dataIndex : 'toCheckNumber'
		}, {
			text : 'Total Amount',
			width : 80,
			hidden : false,
			align : 'right',
			dataIndex : 'netAmount',
			renderer : function(value, metaData) {
				metaData.tdStyle = "color : black !important";
				return (value == null || value == 0) ? "0.00" : Ext.util.Format.number(value, "0.00");
			}
		}, {
			text : 'Invoice Total',
			width : 80,
			hidden : false,
			align : 'right',
			dataIndex : 'invoiceTotal',
			renderer : function(value, metaData) {
				metaData.tdStyle = "color : black !important";
				return (value == null || value == 0) ? "0.00" : Ext.util.Format.number(value, "0.00");
			}
		}, {
			text : 'User',
			width : 100,
			hidden : false,
			dataIndex : 'userId'
		}, {
			text : 'Check Numbers Assigned',
			width : 120,
			hidden : true,
			dataIndex : 'isCheckNumbersAssigned'
		}, {
			text : 'Checks Printed',
			width : 120,
			hidden : true,
			dataIndex : 'isChecksPrinted',
			renderer : function(value, metaData) {
				metaData.tdStyle = "color : black !important";
				return value;
			}
		}, {
			text : 'Sent To Accounting',
			width : 120,
			hidden : true,
			dataIndex : 'isSentToAccounting'
		}, {
			text : 'Adjustment',
			width : 120,
			hidden : true,
			dataIndex : 'isAdjustment'
		}, {
			text : 'Check Reissue',
			width : 120,
			hidden : true,
			dataIndex : 'isCheckReIssue'
		}, {
			text : 'Errors',
			width : 60,
			hidden : false,
			dataIndex : 'errors'
		}, {
			text : 'Warnings',
			width : 80,
			hidden : false,
			dataIndex : 'warnings'
		}, {
			text : 'Credit Terms',
			width : 150,
			hidden : false,
			dataIndex : 'creditTerms'
		}, {
			text : 'On-Hold',
			width : 80,
			hidden : true,
			dataIndex : 'isOnHold'
		}, {
			text : 'IsExecutivePay',
			width : 100,
			hidden : true,
			dataIndex : 'isExecutivePay'
		}, {
			text : 'ACH Debit',
			width : 100,
			dataIndex : 'isAchDebit'
		}, {
			text : 'Approve',
			width : 120,
			dataIndex : 'isApprove'
		},{
			text : 'ACH Debit Notes',
			width : 120,
			dataIndex : 'achDebitNotes'
		}, {
			text : 'ACH Debit Approved',
			width : 100,
			hidden : true,
			dataIndex : 'Isachdebitapproved'
		}, {
			text : 'Date Printed',
			width : 120,
			hidden : true,
			dataIndex : 'datePrinted'
		}, {
			text : 'Time Printed',
			width : 120,
			hidden : true,
			dataIndex : 'timePrinted'
		}, {
			text : 'Invoice Locked For ACH Debit',
			width : 120,
			hidden : true,
			dataIndex : 'isInvoiceLockedForACHDebit'
		}, {
			text : 'Invoice Report Name',
			width : 60,
			hidden : true,
			dataIndex : 'invoiceRptName'
		}],
		bind : {
			store : '{invoiceList}'
		},
		flex : 3,
		listeners : {
			headerclick : 'onSelectedCheckBox'
		}
	}, {
		xtype : 'main-eor-invoiceform',
		dockedItems : [{
			xtype : 'toolbar',
			dock : 'top',
			overflowX: 'scroll',
			// enableOverflow : true,
			reference : 'invoiceBottomToolbar',
			items : [{
				xtype : 'button',
				text : 'Clear',
				handler : 'onClearBtnClick',
				margin : '0 0 0 0'
			},  {
				xtype : 'button',
				text : 'UnFinalize',
				reference : 'btnUnFinalize',
					margin : '0 0 3 0',
//				hidden : !Permission.isUserAuthorized("InvoiceUnFinalize",null),
				handler : 'onUnFinalizeBtnClick'
			}, {
				xtype : 'button',
				text : 'Remap Fringes',
				reference : 'btnRemapFringes',
				margin : '0 0 3 0',
				handler : 'onRemapFringesBtnClick'
			}, {
				xtype : 'button',
				text : 'Regenerate Reports',
				reference : 'btnRegenerateReports',
				margin : '0 0 3 0',
//				hidden : (!(Permission.isUserAuthorized("Invoicing", null)) || (!Permission.getIsMasterAdmin())) ? false : true,
				handler : 'onRegenerateReportBtnClick'
			}, {
				xtype : 'button',
				text : 'Adjust Taxes',
				reference : 'btnAujustTaxes',
				margin : '0 0 3 0',
//				hidden : Permission.isUserAuthorized("InvoiceAdjustTaxes", null),
				handler : 'onAdjustTaxesBtnClick'
			}, {
				xtype : 'button',
				text : 'Adjust Deductions',
				reference : 'btnAujustDeductions',
				margin : '0 0 3 0',
//				hidden : Permission.isUserAuthorized("InvoiceAdjustDeductions", null),
				handler : 'onAdjustDeductionsBtnClick'
			}, {
				xtype : 'button',
				text : 'Adjust Billing',
				reference : 'btnAdjustBilling',
				margin : '0 0 3 0',
				// hidden : !Permission.isUserAuthorized("InvoiceAdjustBilling",null),
				handler : 'onAdjustBillingBtnClick'
			}, {
				xtype : 'button',
				text : 'Display Reports',
				margin : '0 0 3 0',
				reference : 'btnInvoiceDisplayReports',
				handler : 'onDisplayReportBtnClick'
			}, {
				xtype : 'button',
				text : 'Print Checks',
				reference : 'btnPrintChecks',
				margin : '0 0 3 0',
				id: 'btnPrintChecks',
				// hidden : (!Permission.isUserAuthorized("InvoicePrintChecks",null) || !Permission.isUserAuthorized("InvoiceReprintChecks",null)),
				handler : 'onPrintChecksBtnClick'
			}, {
				xtype : 'button',
				text : 'Print Reports',
				reference : 'btnPrintReports',
				margin : '0 0 3 0',
				handler : 'onPrintReportsBtnClick'
			}, {
				xtype : 'button',
				text : 'Export Reports',
				reference : 'btnExportReports',
				margin : '0 0 3 0',
				handler : 'onExportReportsBtnClick'
			},  {
				xtype : 'button',
				text : 'Export Payroll Uploads',
				reference : 'btnExportPayrollUploads',
				margin : '0 0 3 0',
				handler : 'onExportReportsBtnClick'
			},{
				xtype : 'button',
				text : 'Upload Invoice',
				reference : 'btnUploadInvoice',
				margin : '0 0 3 0',
				handler : 'onUploadInvoiceBtnClick'
			},{
				xtype : 'button',
				text : 'Notes',
				reference : 'btnNotes',
				iconCls : 'note-icon',
				margin : '0 0 3 0',
//				hidden : (!Permission.isUserAuthorized("Invoicing", null) || !Permission.getIsMasterAdmin()) ? false : true,
				handler : 'onNotesBtnClick'
			}, {
				xtype : 'button',
				text : 'Hold from GL',
				reference : 'holdFromGLBtn',
				margin : '0 0 3 0',
				/* hidden : !Permission.isUserAuthorized("InvoiceHoldFromGL",null), */
				handler : 'onHoldfromGLBtnClick'
			}, {
				xtype : 'button',
				text : 'Refresh List',
				iconCls : 'refresh-icon',
				margin : '0 0 3 0',
				handler : 'onRefreshBtnClick'
			},{
				xtype : 'button',
				text : 'Upload',
				reference : 'uploadFileRef',
				margin : '0 0 3 0',
				handler : 'onUploadBtnClick'
			}, {
				xtype : 'button',
				text : 'COD',
				reference : 'achDebitBtn',
				margin : '0 0 3 0',
				handler : 'onACHDebitBtnClick'
			}, {
				xtype : 'button',
				text : 'Unclick COD',
				reference : 'achDebitBtnUnclick',
				margin : '0 0 3 0',
				handler : 'onACHDebitBtnUnClick'
			}, {
				xtype : 'button',
				text : 'Funds Received',//1816
				reference : 'achDebitApprovedBtn',
				margin : '0 0 3 0',
				handler : 'onACHDebitApprovedBtnClick'
			}, {
				xtype : 'button',
				text : 'ACH Debit Notes',
				reference : 'achDebitNoteBtn',
				margin : '0 0 3 0',
				handler : 'onACHDebitNoteBtnClick'
			}, {
				xtype : 'button',
				text : 'Approve',
				reference : 'approvebtn',
				margin : '0 0 3 0',
				handler : 'onApproveBtnClick'
			},{
		        xtype: 'form',
		        hidden : true,
		        items: {
		            xtype: 'filefield',
		            itemId : 'uploadInvoiceFile',
		            name : 'file',
		            listeners: {
		                change: 'uploadFile'
		            }
		        }
		    }]
		}],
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