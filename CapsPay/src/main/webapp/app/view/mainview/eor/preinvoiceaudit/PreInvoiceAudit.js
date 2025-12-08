/**
 * Main -> EOR - PreInvoice/audit detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.preinvoiceaudit.PreInvoiceAudit', {
	extend : 'Ext.container.Container',
	xtype : 'main-eor-preinvoiceaudit',
	title : 'Pre-Invoice/Audit',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.eor.preinvoiceaudit.PreInvoiceAuditController', 'CapsPay.view.mainview.eor.preinvoiceaudit.PreInvoiceAuditModel', 'CapsPay.view.mainview.eor.preinvoiceaudit.PreInvoiceAuditForm', 'CapsPay.view.common.CustomGrid'],
	controller : 'main-eor-preinvoiceaudit-viewctrl',
	viewModel : {
		type : 'main-eor-preinvoiceaudit-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'preInvoiceAuditListGrid',
	formReference : 'preInvoiceAuditForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'center',
		xtype : 'grid',
		viewConfig : {
			enableTextSelection:true,
			// based upon adjustment change the row
			// color of grid row
			getRowClass : function(record, rowIndex, rowParams, store) {
				if (record.get('isAchDebitApproved') === 1) {
					return 'bw-grid-adjustment-cpg';
				}
				if (record.get('isNetCalcError')===1 || record.get('isInvoiceTotalMismatch')===1) {
                    return 'bw-grid-adjustment-cp';
                }
				if (record.get('isAdjustment') === 1) {
					return 'bw-grid-adjustment';
				} else {
					return 'bw-grid-open';
				}
				
			}
		},
		reference : 'preInvoiceAuditListGrid',
		titleText : 'Invoice Groups for Audit',
		dockedItems : [{
			xtype : 'form',
			border : false,
			bodyPadding : 5,
			dock : 'top',
			layout : 'column',
			reference : 'panelPreInvoiceSearch',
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
						minWidth : 300
					},
					queryMode : 'local',
					bind : {
						store : '{preInvoiceOfficeComboList}'
					},
					reference : 'cmbPreInvoiceOffice',
					listeners : {
						select : 'onPreInvoiceOfficeSelect'
					},
					name : 'officeId'
				}, {
					xtype : 'checkbox',
					fieldLabel : 'All Users',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbPreInvoiceAllUsers',
					name : 'isFromAllUsers',
					listeners : {
						change : 'onPreInvoiceAllUsersSelect'
					}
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
					reference : 'cbPreInvoiceAllClients',
					name : 'isFromAllClients',
					listeners : {
						change : 'onPreInvoiceAllClientsSelect'
					}
				}, {
					xtype : 'checkbox',
					fieldLabel : 'All Projects',
					reference : 'cbPreInvoiceAllProjects',
					name : 'isFromAllProjects',
					listeners : {
						change : 'onPreInvoiceAllProjectsSelect'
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
					minValue : 0,
					hideTrigger : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					reference : 'batch',
					vtype : 'number',
					name : 'batchId',
					listeners : {
						specialkey : 'onEnterClick'
					}
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'BatchType',
					valueField : 'batchType',
					reference : 'batchType',
					displayField : 'batchTypeName',
					/* forceSelection : true, */
					listConfig : {
						minWidth : 100
					},
					queryMode : 'local',
					bind : {
						store : '{batchTypesList}'
					},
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
					minValue : 0,
					hideTrigger : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					vtype : 'number',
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
					minValue : 0,
					labelWidth : 55,
					hideTrigger : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					vtype : 'number',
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
					format : Helper.getDefaultDateFormat(),
					name : 'fromPayDate',
					reference : 'fromPayDate'
				}, {
					xtype : 'datefield',
					fieldLabel : 'To Pay Date',
					reference : 'toPayDate',
					format : Helper.getDefaultDateFormat(),
					name : 'toPayDate',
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
					handler : 'onPreInvoiceSearchBtnClick'
				}]
			}]
			
		}, {
			dock : 'bottom',
			xtype : 'pagingtoolbar',
			bind : {
				store : '{preInvoiceGroupList}'
			},
			displayInfo : true
		}],

		// selType : 'checkboxmodel', // for checkbox selection model
		selModel : {
			selType : 'checkboxmodel',
			listeners: {
	            select: 'onSelectPreInvoiceGridRow'
	        }
		},
		// for paging
		enablePaging : {
			storeName : '{preInvoiceGroupList}'
		},
		columns : [{
			text : 'Update Count',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Office',
			width : 60,
			hidden : false,
			dataIndex : 'officeName'
		}, {
			text : 'Client',
			minWidth : 200,
			hidden : false,
			dataIndex : 'clientName'
		}, {
			text : 'Client Id',
			width : 80,
			hidden : true,
			dataIndex : 'clientId'
		}, {
			text : 'Project',
			minWidth : 200,
			hidden : false,
			dataIndex : 'projectName'
		}, {
			text : 'Project Id',
			width : 80,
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
			text : 'Status',
			width : 100,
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
		}, {
			text : 'Approval Status',
			width : 150,
			hidden : false,
			dataIndex : 'approvalStatus'
		}, {
			text : 'Check Print Date',
			width : 100,
			hidden : false,
			dataIndex : 'checkPrintDate'
		}, {
			text : 'Auto Mode',
			width : 80,
			hidden : false,
			dataIndex : 'isAutoMode'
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
			text : 'Pre-InvoiceTotal',
			width : 80,
			hidden : false,
			dataIndex : 'invoiceTotal',
			renderer : Ext.util.Format.numberRenderer('0.00')
		},{
			text : 'Notes',
			width : 60,
			hidden : (Helper.isClientUser() ? true : false),
			dataIndex : 'notes'
		}, {
			text : 'Office Id',
			width : 80,
			hidden : true,
			dataIndex : 'officeId'
		}, {
			text : 'User',
			width : 90,
			hidden : false,
			dataIndex : 'userId'
		}, {
			text : 'Adjustment',
			width : 110,
			hidden : true,
			dataIndex : 'isAdjustment'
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
		},  {
			text : 'Credit Terms',
			width : 150,
			hidden : false,
			dataIndex : 'creditTerms'
		},  {
			text : 'ACH Debit',
			width : 100,
			dataIndex : 'isAchDebit'
		}, {
			text : 'ACH Debit Notes',
			width : 120,
			dataIndex : 'achDebitNotes'
		},  {
			text : 'ACH Debit Approved',
			width : 100,
			hidden : true,
			dataIndex : 'Isachdebitapproved'
		},  {
			text : 'Invoice Locked For ACH Debit',
			width : 120,
			hidden : true,
			dataIndex : 'isInvoiceLockedForACHDebit'
		}, {
			text : 'Invoice Report Name',
			width : 60,
			hidden : true,
			dataIndex : 'invoiceRptName'
		}, {
			text : 'Client Batch Entry Report Name',
			minWidth : 200,
			hidden : true,
			dataIndex : 'clientBatchEntryRptName'
		},{
			text : 'Batch Entry Report Name',
			minWidth : 200,
			hidden : true,
			dataIndex : 'batchEntryRptName'
		}, {
			text : 'Batch Type',
			width : 70,
			hidden : true,
			dataIndex : 'batchListType'
		}, {
			text : 'Net Calc Error',
			width : 40,
			hidden : true,
			dataIndex : 'isNetCalcError'
		}, {
			text : 'Invoice Total Mismatch',
			width : 40,
			hidden : true,
			dataIndex : 'isInvoiceTotalMismatch'
		},
		{
			text : 'Finalized',
			width : 40,
			hidden : true,
			dataIndex : 'isFinalized'
		}],
		bind : {
			store : '{preInvoiceGroupList}'
		},
		flex : 3,
		listeners : {
			itemclick : 'onPreInvoiceGroupSelection',
		    headerclick : 'onSelectedCheckBox'
		}
	}, {
		xtype : 'main-eor-preinvoiceauditform',
		dockedItems : [{
			xtype : 'toolbar',
			overflowX: 'scroll',
			dock : 'top',
			reference : 'preInvoiceBottomToolbar',
			items : [{
				xtype : 'button',
				text : 'Clear',
				handler : 'onClearBtnClick'
			}, {
				xtype : 'button',
				text : 'Upload TCR',
				reference : 'btnUploadTcr',
				handler : 'onUploadReportBtnClick'
			},
				{
					xtype : 'button',
					text : 'Hot Budget',
					reference : 'btnHotBudget',
					handler : 'onHotBudgettBtnClick'
			},{
				xtype : 'button',
				text : 'Update Due Date',
				iconCls : 'save-icon',
				reference : 'btnUpdateDueDate',
				// hidden : Permission.isUserAuthorized("PreInvAudit", null),
				handler : 'onUpdateDueDateBtnClick'
			}, {
				xtype : 'button',
				text : 'Un-Consolidate',
				reference : 'btnUnConsolidate',
				// hidden : Permission.isUserAuthorized("PreInvAudit", null),
				handler : 'onUnConsolidateBtnClick'
			}, {
				xtype : 'button',
				text : 'Re-Run Invoicing',
				reference : 'btnReRunInvoicing',
				// hidden : Permission.isUserAuthorized("PreInvAudit", null),
				handler : 'onReRunInvoiceBtnClick'
			}, {
				xtype : 'button',
				text : 'Regenerate Reports',
				reference : 'btnRegenerateReports',
				// hidden : Permission.isUserAuthorized("PreInvAudit", null),
				handler : 'onRegenerateReportBtnClick'
			}, {
				xtype : 'button',
				text : 'Display Reports',
				reference : 'btnPreInvoiceDisplayReports',
				// hidden : Permission.isUserAuthorized("PreInvAudit", null),
				handler : 'onDisplayReportBtnClick'
			}, {
				xtype : 'button',
				text : 'Upload Pre-Invoice',
				reference : 'btnUploadPreInvoice',
				handler : 'onUploadReportBtnClick'
			}, {
				xtype : 'button',
				text : 'Batch Entry Audit',
				// iconCls : 'btnDisplayReports',
				reference : 'btnBatchAuditEntryReport',
				handler : 'onBatchEntryAuditReportBtnClick'
			}, {
				xtype : 'button',
				text : 'Client Batch Entry Audit',
				reference : 'btnClientBatchAuditEntryReport',
				// iconCls : 'btnDisplayReports',
				handler : 'onBatchEntryAuditReportBtnClick'
			}, {
				xtype : 'button',
				text : 'Upload CBEA',
				reference : 'btnUploadCBEA',
				handler : 'onUploadReportBtnClick'
			},{
				xtype : 'button',
				text : 'Finalize',
				reference : 'btnFinalize',
				// hidden : Permission.isUserAuthorized("PreInvAudit", null),
				handler : 'onFinalizeBtnClick'
			}, {
				xtype : 'button',
				text : 'Notes',
				reference : 'btnNotes',
				iconCls : 'note-icon',
				handler : 'onNotesBtnClick'
                }, {
                    xtype: 'button',
                    reference: 'savePageViewRef',
                    text: 'Save Page View',
                    handler: 'onSavePageViewBtnClick'
                },
                {
                    xtype: 'button',
                    reference: 'defaultPageViewRef',
                    text: 'Default Page View',
                    handler: 'onDefaultPageViewBtnClick'
                },
                {
                    xtype: 'button',
                    text: 'Refresh',
                    iconCls: 'refresh-icon',
                    handler: 'onRefreshBtnClick'
                }, {
				xtype : 'hiddenfield',
				fieldLabel : 'userPreferencePageView Id',
				reference : 'userPreferencePageViewId',
				name : 'userPreferencePageViewId'
			}, {
				xtype : 'hiddenfield',
				fieldLabel : 'updateCount',
				reference : 'updateCount',
				name : 'updateCount'
			}, {
				xtype : 'button',
				text : 'COD',
				reference : 'achDebitBtn',
				handler : 'onACHDebitBtnClick'
			}, {
				xtype : 'button',
				text : 'Unclick COD',
				reference : 'achDebitBtnUnclick',
				handler : 'onACHDebitBtnUnClick'
			}, {
				xtype : 'button',
				text : 'Funds Received',//1816
				reference : 'achDebitApprovedBtn',
				handler : 'onACHDebitApprovedBtnClick'
			}, {
				xtype : 'button',
				text : 'ACH Debit Notes',
				reference : 'achDebitNoteBtn',
				handler : 'onACHDebitNoteBtnClick'
			}, {
				xtype : 'button',
				text : 'Export Reports',
				reference : 'btnExportReports',
				handler : 'onExportReportsBtnClick'
			}
			]
		}],
		region : 'south',
		url : 'preInvoiceAuditController/updateDueDateOfInvoiceGroup',
		flex : 1,
		maxHeight : 100,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'preInvoiceAuditForm'
	}],
	listeners : {
		beforerender : 'checkPreviledgeBeforeViewRender',
		afterrender : 'populateDefaultValuesAfterViewRender'
	}
});