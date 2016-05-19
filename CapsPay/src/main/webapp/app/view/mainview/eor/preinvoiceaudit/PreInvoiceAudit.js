/**
 * Main -> EOR - PreInvoice/audit detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.preinvoiceaudit.PreInvoiceAudit',
				{
					extend : 'Ext.container.Container',
					xtype : 'main-eor-preinvoiceaudit',
					title : 'Pre-Invoice/Audit',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.mainview.eor.preinvoiceaudit.PreInvoiceAuditController',
							'CapsPay.view.mainview.eor.preinvoiceaudit.PreInvoiceAuditModel',
							'CapsPay.view.mainview.eor.preinvoiceaudit.PreInvoiceAuditForm',
							'CapsPay.view.common.CustomGrid' ],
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
					items : [
							{
								region : 'center',
								xtype : 'grid',
								viewConfig : {
									// based upon adjustment change the row
									// color of grid row
									getRowClass : function(record, rowIndex, rowParams, store) {
										if (record.get('isAdjustment') === 1)
											return 'bw-grid-adjustment';
										else
											return 'bw-grid-open';
									}
								},
								reference : 'preInvoiceAuditListGrid',
								titleText : 'Invoice Groups for Audit',
								dockedItems : [ {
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
									items : [
											{
												columnWidth : .20,
												maxWidth : 240,
												defaults : {
													labelWidth : 55,
													labelSeparator : ''
												},
												items : [
														{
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
														},
														{
															xtype : 'checkbox',
															fieldLabel : 'All Users',
															inputValue : 1,
															uncheckedValue : 0,
															reference : 'cbPreInvoiceAllUsers',
															name : 'isFromAllUsers',
															listeners : {
																change : 'onPreInvoiceAllUsersSelect'
															}
														} ]
											},
											{
												columnWidth : .10,
												maxWidth : 85,
												defaults : {
													inputValue : 1,
													uncheckedValue : 0,
													labelWidth : 65,
													labelSeparator : '',
													checked : false
												},
												items : [
														{
															xtype : 'checkbox',
															fieldLabel : 'All Clients',
															reference : 'cbPreInvoiceAllClients',
															name : 'isFromAllClients',
															listeners : {
																change : 'onPreInvoiceAllClientsSelect'
															}
														},
														{
															xtype : 'checkbox',
															fieldLabel : 'All Projects',
															reference : 'cbPreInvoiceAllProjects',
															name : 'isFromAllProjects',
															listeners : {
																change : 'onPreInvoiceAllProjectsSelect'
															}
														} ]
											},
											{
												columnWidth : .15,
												maxWidth : 180,
												defaults : {
													labelWidth : 60,
													labelSeparator : ''
												},
												items : [ {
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
												},{
													xtype : 'combo',
													selectOnFocus : true,
													fieldLabel : 'BatchType',
													valueField : 'batchType',
													reference : 'batchType',
													displayField : 'batchTypeName',
													/*forceSelection : true,*/
													listConfig : {
														minWidth : 100
													},
													queryMode : 'local',
													bind : {
														store : '{batchTypesList}'
													},
													name : 'batchType'
											}]
											},
											{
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
													minValue : 0,
													hideTrigger : true,
													keyNavEnabled : false,
													mouseWheelEnabled : false,
													vtype : 'number',
													name : 'invoiceNumber',
													listeners : {
														specialkey : 'onEnterClick'
													}
												},{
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
													name : 'status'
											}]
											},
											{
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
													minValue : 0,
													hideTrigger : true,
													keyNavEnabled : false,
													mouseWheelEnabled : false,
													vtype : 'number',
													name : 'invoiceGroupId',
													listeners : {
														specialkey : 'onEnterClick'
													}
												} ]
											},
											{
												columnWidth : .18,
												maxWidth : 210,
												defaults : {
													labelWidth : 85,
													labelSeparator : ''
												},
												items : [
														{
															xtype : 'datefield',
															fieldLabel : 'From Pay Date',
															reference : 'fromPayDate',
															format : Helper.getDefaultDateFormat(),
															name : 'fromPayDate',
															reference : 'fromPayDate'
														},
														{
															xtype : 'datefield',
															fieldLabel : 'To Pay Date',
															reference : 'toPayDate',
															format : Helper.getDefaultDateFormat(),
															name : 'toPayDate',
															reference : 'toPayDate'
														} ]
											},
											{
												columnWidth : .07,
												maxWidth : 70,
												layout : {
													type : 'vbox',
													pack : 'start'
												},
												items : [ {
													xtype : 'button',
													text : 'Search',
													handler : 'onPreInvoiceSearchBtnClick'
												}
												]
											} ]
								},{
									dock : 'bottom',
									xtype : 'pagingtoolbar',
									bind : {
										store : '{preInvoiceGroupList}'
									},
									displayInfo : true
								} ],

								columns : [
										{
											xtype : 'rownumberer', minWidth : 40
										},
										{
											text : 'Update Count',
											minWidth : 100,
											hidden : true,
											dataIndex : 'updateCount'
										},
										{
											text : 'Office',
											minWidth : 120,
											hidden : false,
											dataIndex : 'officeName'
										},
										{
											text : 'Client',
											minWidth : 200,
											flex : 1,
											hidden : false,
											dataIndex : 'clientName'
										},
										{
											text : 'Client Id',
											minWidth : 100,
											hidden : true,
											dataIndex : 'clientId'
										},
										{
											text : 'Project',
											minWidth : 200,
											hidden : false,
											dataIndex : 'projectName'
										},
										{
											text : 'Project Id',
											minWidth : 120,
											hidden : true,
											dataIndex : 'projectId'
										},
										{
											text : 'Inv Grp',
											minWidth : 120,
											hidden : false,
											dataIndex : 'invoiceGroupId'
										},
										{
											text : 'Invoice Numbers',
											minWidth : 120,
											hidden : false,
											dataIndex : 'invoiceList'
										},
										{
											text : 'Batches',
											minWidth : 120,
											hidden : false,
											dataIndex : 'batchList'
										},
										{
											text : 'Status',
											minWidth : 120,
											hidden : false,
											dataIndex : 'invoiceGroupStatus',
											renderer : this.renderInvoiceGroupStatus
										},
										{
											text : 'Due Date',
											minWidth : 100,
											hidden : false,
											dataIndex : 'dueDate'
										},
										{
											text : 'Pay Date',
											minWidth : 100,
											hidden : false,
											dataIndex : 'payDate'
										},
										{
											text : 'Invoices',
											minWidth : 200,
											hidden : false,
											dataIndex : 'numberOfInvoices'
										},
										{
											text : 'Timecards',
											minWidth : 100,
											hidden : false,
											dataIndex : 'numberOfTimecards'
										},
										{
											text : 'Notes',
											minWidth : 100,
											hidden : (Helper.isClientUser() ? true : false),
											dataIndex : 'notes'
										}, {
											text : 'Office Id',
											minWidth : 80,
											hidden : true,
											dataIndex : 'officeId'
										}, {
											text : 'User',
											minWidth : 100,
											hidden : false,
											dataIndex : 'userId'
										}, {
											text : 'Adjustment',
											minWidth : 120,
											hidden : true,
											dataIndex : 'isAdjustment'
										}, {
											text : 'Errors',
											minWidth : 100,
											hidden : false,
											dataIndex : 'errors'
										}, {
											text : 'Warnings',
											minWidth : 100,
											hidden : false,
											dataIndex : 'warnings'
										} ],
								bind : {
									store : '{preInvoiceGroupList}'
								},
								flex : 3,
								listeners : {
									itemclick : 'onPreInvoiceGroupSelection'
								}
							},
							{
								xtype : 'main-eor-preinvoiceauditform',
								dockedItems : [ {
									xtype : 'toolbar',
									dock : 'top',
									reference : 'preInvoiceBottomToolbar',
									items : [
											{
												xtype : 'button',
												text : 'Clear',
												handler : 'onClearBtnClick'
											},
											{
												xtype : 'button',
												text : 'Update Due Date',
												iconCls : 'save-icon',
												reference : 'btnUpdateDueDate',
//												hidden : Permission.isUserAuthorized("PreInvAudit", null),
												handler : 'onUpdateDueDateBtnClick'
											},
											{
												xtype : 'button',
												text : 'Un-Consolidate',
												reference : 'btnUnConsolidate',
//												hidden : Permission.isUserAuthorized("PreInvAudit", null),
												handler : 'onUnConsolidateBtnClick'
											},
											{
												xtype : 'button',
												text : 'Re-Run Invoicing',
												reference : 'btnReRunInvoicing',
//												hidden : Permission.isUserAuthorized("PreInvAudit", null),
												handler : 'onReRunInvoiceBtnClick'
											},
											{
												xtype : 'button',
												text : 'Regenerate Reports',
												reference : 'btnRegenerateReports',
//												hidden : Permission.isUserAuthorized("PreInvAudit", null),
												handler : 'onRegenerateReportBtnClick'
											},
											{
												xtype : 'button',
												text : 'Display Reports',
												reference : 'btnPreInvoiceDisplayReports',
//												hidden : Permission.isUserAuthorized("PreInvAudit", null),
												handler : 'onDisplayReportBtnClick'
											},
											{
												xtype : 'button',
												text : 'Batch Audit Entry Report',
//												iconCls : 'btnDisplayReports',
												reference : 'btnBatchAuditEntryReport',
												handler : 'onBatchEntryAuditReportBtnClick'
											},
											{
												xtype : 'button',
												text : 'Client Batch Audit Entry Report',
												reference : 'btnClientBatchAuditEntryReport',
//												iconCls : 'btnDisplayReports',
												handler : 'onBatchEntryAuditReportBtnClick'
											},
											{
												xtype : 'button',
												text : 'Finalize',
												reference : 'btnFinalize',
//												hidden : Permission.isUserAuthorized("PreInvAudit", null),
												handler : 'onFinalizeBtnClick'
											},
											{
												xtype : 'button',
												text : 'Notes',
												reference : 'btnNotes',
												iconCls : 'note-icon',
												handler : 'onNotesBtnClick'
											},
											{
												xtype : 'button',
												text : 'Refresh',
												iconCls : 'refresh-icon',
												handler : 'onRefreshBtnClick'
											}
											/*,
											{
												xtype : 'button',
												text : 'Clear Filter',
												iconCls : 'clearFilter-icon',
												iconAlign : 'left',
												scale : 'small',
												disabled : true,
												handler : 'onClearFilterBtnClick'
											}*/ ]
								} ],
								region : 'south',
								url : 'preInvoiceAuditController/updateDueDateOfInvoiceGroup',
								flex : 1,
								maxHeight : 100,
								split : true,
								collapsible : true,
								hideCollapseTool : true,
								header : false,
								reference : 'preInvoiceAuditForm'
							}
					],
					listeners : {
						beforerender : 'checkPreviledgeBeforeViewRender',
						afterrender : 'populateDefaultValuesAfterViewRender'
					}
				});