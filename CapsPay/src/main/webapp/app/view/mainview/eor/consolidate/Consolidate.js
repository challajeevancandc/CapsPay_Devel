/**
 * Main -> EOR - consolidate detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.consolidate.Consolidate', {
	extend : 'Ext.container.Container',
	xtype : 'main-eor-consolidate',
	title : 'Consolidate',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.mainview.eor.consolidate.ConsolidateController',
			'CapsPay.view.mainview.eor.consolidate.ConsolidateModel',
			'CapsPay.view.mainview.eor.consolidate.ConsolidateForm',
			'CapsPay.view.common.CustomGrid' ],
	controller : 'main-eor-consolidate-viewctrl',
	viewModel : {
		type : 'main-eor-consolidate-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'consolidateListGrid',
	formReference : 'consolidateForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		modelName : 'CapsPay.model.eor.Consolidate',
		titleText : 'Select Batches to consolidate',
		dockedItems : [ {
			xtype : 'form',
			border : false,
			bodyPadding : 5,
			dock : 'top',
			layout : 'column',
			reference : 'panelConsolidateSearch',
			bodyStyle : 'background:none !important;',
			defaults : {
				margin : '0 0 0 10',
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch',
					pack : 'start'
				}
			},
			
			items : [ {
				columnWidth : .25,
				maxWidth : 250,
				defaults : {
					labelSeparator : ''
				},
				items : [ {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Invoice Office',
					valueField : 'officeId',
					displayField : 'processCenterName',
					forceSelection : true,
					listConfig : {
						minWidth : 200
					},
					queryMode : 'local',
					bind : {
						store : '{consolidateOfficeComboList}'
					},
					reference : 'cmbInvoiceOffice',
					listeners : {
						select : 'onConsolidateOfficeSelect'
					},
					name : 'officeId'
				}, {
					xtype : 'checkbox',
					fieldLabel : 'All Users',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbAllUsers',
					name : 'isFromAllUsers',
					listeners : {
						change : 'onConsolidateAllUsersSelect'
					}
				} ]
			}, {
				columnWidth : .15,
				maxWidth : 130,
				defaults : {
					labelSeparator : '',
					inputValue : 1,
					uncheckedValue : 0,
					checked : true
				},
				items : [ {
					xtype : 'checkbox',
					fieldLabel : 'All Clients',
					reference : 'cbAllClients',
					name : 'isFromAllClients',
					listeners : {
						change : 'onConsolidateAllClientsSelect'
					}
				}, {
					xtype : 'checkbox',
					fieldLabel : 'All Projects',
					reference : 'cbAllProjects',
					name : 'isFromAllProjects',
					listeners : {
						change : 'onConsolidateAllProjectsSelect'
					}
				} ]
			}, {
				columnWidth : .25,
				maxWidth : 250,
				defaults : {
					labelSeparator : ''
				},
				items : [ {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Client Parent',
					valueField : 'clientId',
					displayField : 'clientName',
					queryMode : 'local',
					name : 'clientId',
					reference : 'clientParentCmb',
					listConfig : {
						minWidth : 300
					},
					bind : {
						store : '{consolidateClientParentComboList}'
					},
					listeners : {
						select : 'onConsolidateClientParentSelect'
					}
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Billing Pool',
					valueField : 'clientBillingPoolId',
					displayField : 'poolName',
					queryMode : 'local',
					name : 'clientBillingPoolId',
					reference : 'clientBillingPoolCmb',
					listConfig : {
						minWidth : 300
					},
					bind : {
						store : '{consolidateBillingPoolComboList}'
					},
					listeners : {
						select : 'onConsolidateBillingPoolSelect'
					}
				} ]
			}, {
				columnWidth : .20,
				maxWidth : 210,
				defaults : {
					labelSeparator : ''
				},
				items : [ {
					xtype : 'datefield',
					fieldLabel : 'From Due Date',
					format : Helper.getDefaultDateFormat(), //'m/d/Y'
					name : 'fromDate',
					/*value : new Date(),*/
					reference : 'fromDate'
				}, {
					xtype : 'datefield',
					fieldLabel : 'To Due Date',
					format : Helper.getDefaultDateFormat(),
					name : 'toDate',
					/*value : new Date(),*/
					reference : 'toDate'
				} ]
			}, {
				columnWidth : .15,
				layout : {
					type : 'vbox',
					pack : 'start'
				},
				items : [ {
					xtype : 'button',
					text : 'Search',
					handler : 'onConsolidateSearchBtnClick'
				}
				/*, {
					xtype : 'button',
					margin : '5 0 0 0',
					text : 'Clear Filter',
					iconCls : 'clearFilter-icon',
					iconAlign : 'left',
					scale : 'small',
					handler : 'onConsolidateClearFilterBtnClick'
				} */
				]
			} ]
		} ],
		selType : 'checkboxmodel', // for checkbox selection model
		// for paging
		enablePaging : {
			storeName : '{consolidateBatchList}'
		},
		reference : 'consolidateListGrid',
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'Update Count',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Process Office',
			minWidth : 120,
			hideable : false,
			dataIndex : 'officeName'
		}, {
			text : 'Client',
			minWidth : 200,
			flex : 1,
			hideable : false,
			dataIndex : 'clientName'
		}, {
			text : 'ClientId',
			minWidth : 100,
			hidden : true,
			dataIndex : 'clientId'
		}, {
			text : 'Project',
			minWidth : 200,
			hideable : false,
			dataIndex : 'projectName'
		}, {
			text : 'ProjectId',
			minWidth : 120,
			hidden : true,
			dataIndex : 'projectId'
		}, {
			text : 'Batch Number',
			minWidth : 150,
			hideable : false,
			dataIndex : 'batchId'
		}, {
			text : 'Batch Type',
			minWidth : 100,
			hideable : false,
			hidden : (Helper.isClientUser() == true) ? true : false,
			dataIndex : 'batchType'
		}, {
			text : 'Batch Description',
			minWidth : 200,
			hidden : true,
			dataIndex : 'batchDescription'
		}, {
			text : 'Batch Status',
			minWidth : 100,
			hideable : false,
			renderer : this.renderBatchStatus,
			dataIndex : 'batchStatus'
		}, {
			text : 'Client Parent',
			minWidth : 100,
			hidden : true,
			dataIndex : 'clientParentName'
		}, {
			text : 'Billing Pool',
			minWidth : 100,
			hidden : true,
			dataIndex : 'billingPoolName'
		}, {
			text : 'Work Start Date',
			minWidth : 120,
			hideable : false,
			dataIndex : 'workStartDate'
		}, {
			text : 'Timecards',
			minWidth : 100,
			hideable : false,
			dataIndex : 'noOfTimecards'
		}, {
			text : 'Notes',
			minWidth : 100,
			hidden : (Helper.isClientUser() == true) ? true : false,
			dataIndex : 'notes'
		}, {
			text : 'OfficeId',
			minWidth : 100,
			hidden : true,
			dataIndex : 'officeId'
		}, {
			text : 'InvoiceOfficeId',
			minWidth : 150,
			hidden : true,
			dataIndex : 'officeInvoiceId'
		}, {
			text : 'WageBasePerClient',
			minWidth : 150,
			hidden : true,
			dataIndex : 'wageBasePerClient'
		} ],
		bind : {
			store : '{consolidateBatchList}'
		},
		flex : 3,
		listeners : {
			selectionchange : 'onConsolidateBatchesSelection'
		}
	}, {
		xtype : 'main-eor-consolidateForm',
		dockedItems : [ {
			xtype : 'toolbar',
			dock : 'top',
			reference : 'consolidateBottomToolbar',
			items : [ {
				xtype : 'button',
				text : 'Clear',
				reference : 'clearBtn',
				handler : 'onClearBtnClick'
			}, {
				xtype : 'button',
				text : 'Notes',
				iconCls : 'note-icon',
				reference : 'notes',
				handler : 'onNotesBtnClick'
			}, {
				xtype : 'button',
				text : 'Refresh',
				reference : 'refreshBtn',
				iconCls : 'refresh-icon',
				handler : 'onRefreshBtnClick'
			},
			{
				xtype : 'button',
				text : 'Clear Filter',
				iconCls : 'clearFilter-icon',
				disabled : true,
				handler : 'onClearFilterBtnClick',
				reference : 'clearFilterBtn'
			}
			]
		} ],
		region : 'south',
		url : '',
		flex : 1,
		maxHeight : 100,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'consolidateForm'
	}

	],
	listeners : {
		beforerender : 'checkPreviledgeBeforeViewRender',
		afterrender : 'populateDefaultValuesAfterViewRender'
	}
});