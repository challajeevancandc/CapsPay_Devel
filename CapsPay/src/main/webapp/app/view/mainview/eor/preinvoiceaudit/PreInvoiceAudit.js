/**
 * Main -> EOR - PreInvoice/audit detail view
 * 
 * @author kshahu
 */

Ext
		.define(
				'CapsPay.view.mainview.eor.preinvoiceaudit.PreInvoiceAudit',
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
								xtype : 'customgrid',
								viewConfig : {
									//based upon adjustment change the row color of grid row
									getRowClass : this.renderRowColor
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
												maxWidth : 200,
												defaults : {
													labelWidth : 60
												},
												items : [
														{
															xtype : 'combo',
															selectOnFocus : true,
															fieldLabel : 'Office',
															valueField : 'id',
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
															name : 'idOffice'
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
												maxWidth : 100,
												defaults : {
													inputValue : 1,
													uncheckedValue : 0,
													labelWidth : 72,
													checked : true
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
												maxWidth : 150,
												defaults : {
													labelWidth : 50
												},
												items : [ {
													xtype : 'numberfield',
													fieldLabel : 'Batch #',
													minValue : 0, // prevents
													// negative
													// numbers
													// Remove spinner buttons,
													// and arrow key and mouse
													// wheel listeners
													hideTrigger : true,
													keyNavEnabled : false,
													mouseWheelEnabled : false,
													name : 'batchNumber'
												} ]
											},
											{
												columnWidth : .15,
												maxWidth : 150,
												defaults : {
													labelWidth : 60
												},
												items : [ {
													xtype : 'numberfield',
													fieldLabel : 'Invoice #',
													minValue : 0, // prevents
													// negative
													// numbers
													// Remove spinner buttons,
													// and arrow key and mouse
													// wheel listeners
													hideTrigger : true,
													keyNavEnabled : false,
													mouseWheelEnabled : false,
													name : 'invoiceNumber'
												} ]
											},
											{
												columnWidth : .15,
												maxWidth : 150,
												defaults : {
													labelWidth : 60
												},
												items : [ {
													xtype : 'numberfield',
													fieldLabel : 'Inv Grp #',
													minValue : 0, // prevents
													// negative
													// numbers
													// Remove spinner buttons,
													// and arrow key and mouse
													// wheel listeners
													hideTrigger : true,
													keyNavEnabled : false,
													mouseWheelEnabled : false,
													name : 'invoiceGroupNumber'
												} ]
											},
											{
												columnWidth : .18,
												maxWidth : 210,
												defaults : {
													labelWidth : 95
												},
												items : [
														{
															xtype : 'datefield',
															fieldLabel : 'From Pay Date',
															format : Helper
																	.getDefaultDateFormat(), // 'm/d/Y'
															name : 'fromPayDate',
															value : new Date(),
															reference : 'fromPayDate'
														},
														{
															xtype : 'datefield',
															fieldLabel : 'To Pay Date',
															format : Helper
																	.getDefaultDateFormat(),
															name : 'toPayDate',
															value : new Date(),
															reference : 'toPayDate'
														} ]
											},
											{
												columnWidth : .10,
												maxWidth : 110,
												layout : {
													type : 'vbox',
													pack : 'start'
												},
												items : [
														{
															xtype : 'button',
															text : 'Search',
															handler : 'onPreInvoiceSearchBtnClick'
														}
														/*,
														{
															xtype : 'button',
															margin : '5 0 0 0',
															text : 'Clear Filter',
															iconCls : 'clearFilter-icon',
															iconAlign : 'left',
															scale : 'small',
															handler : 'onPreInvoiceClearFilterBtnClick'
														}*/
														
														]
											} ]
								} ],
								// for paging
								enablePaging : {
									storeName : '{preInvoiceGroupList}'
								},
								columns : [
										{
											xtype : 'rownumberer'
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
											text : 'IdClient',
											minWidth : 100,
											hidden : true,
											dataIndex : 'idClient'
										},
										{
											text : 'Project',
											minWidth : 200,
											hidden : false,
											dataIndex : 'projectName'
										},
										{
											text : 'IdProject',
											minWidth : 120,
											hidden : true,
											dataIndex : 'idProject'
										},
										{
											text : 'Inv Grp',
											minWidth : 120,
											hidden : false,
											dataIndex : 'idInvoiceGroup'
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
											dataIndex : 'noOfInvoices'
										},
										{
											text : 'Timecards',
											minWidth : 100,
											hidden : false,
											dataIndex : 'noOfTimecards'
										},
										{
											text : 'Notes',
											minWidth : 100,
											hidden : (Helper.getIsClientUser() ? true
													: false),
											dataIndex : 'notes'
										}, {
											text : 'IdOffice',
											minWidth : 80,
											hidden : true,
											dataIndex : 'idOffice'
										}, {
											text : 'User',
											minWidth : 100,
											hidden : false,
											dataIndex : 'updateUser'
										}, {
											text : 'Adjustment',
											minWidth : 120,
											hidden : true,
											dataIndex : 'adjustment'
										}, {
											text : 'Errors',
											minWidth : 100,
											hidden : false,
											dataIndex : 'error'
										}, {
											text : 'Warnings',
											minWidth : 100,
											hidden : false,
											dataIndex : 'warning'
										} ],
								bind : {
									store : '{preInvoiceGroupList}'
								},
								flex : 3,
								listeners : {
									selectionchange : 'onPreInvoiceGroupSelection'
								}
							}, {
								xtype : 'main-eor-preinvoiceauditform',
								dockedItems : [ {
									xtype : 'toolbar',
									dock : 'top',
									reference : 'preInvoiceBottomToolbar',
									items : [ {
										xtype : 'button',
										text : 'Clear',
										handler : 'onClearBtnClick'
									},
									{
										xtype : 'button',
										text : 'Update Due Date',
										iconCls : 'save-icon',
										hidden : Permission.isUserAuthorized("PreInvAudit",null),
										handler : 'onUpdateDueDateBtnClick'
									},
									{
										xtype : 'button',
										text : 'Un-Consolidate',
										hidden : Permission.isUserAuthorized("PreInvAudit",null),
										handler : 'onUnConsolidateBtnClick'
									},
									{
										xtype : 'button',
										text : 'Re-Run Invoicing',
										hidden : Permission.isUserAuthorized("PreInvAudit",null),
										handler : 'onReRunInvoiceBtnClick'
									},
									{
										xtype : 'button',
										text : 'Regenerate Reports',
										hidden : Permission.isUserAuthorized("PreInvAudit",null),
										handler : 'onRegenerateReportBtnClick'
									},
									{
										xtype : 'button',
										text : 'Display Reports',
										handler : 'onDisplayReportBtnClick'
									},
									{
										xtype : 'button',
										text : 'Finalize',
										hidden : Permission.isUserAuthorized("InvoiceFinalize",null),
										handler : 'onFinalizeBtnClick'
									},
									{
										xtype : 'button',
										text : 'Notes',
										iconCls : 'note-icon',
										handler : 'onNotesBtnClick'
									}, {
										xtype : 'button',
										text : 'Refresh',
										iconCls : 'refresh-icon',
										handler : 'onRefreshBtnClick'
									},
									{
										xtype : 'button',
										text : 'Clear Filter',
										iconCls : 'clearFilter-icon',
										iconAlign : 'left',
										scale : 'small',
										disabled : true,
										handler : 'onClearFilterBtnClick'
									}]
								} ],
								region : 'south',
								url : '',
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