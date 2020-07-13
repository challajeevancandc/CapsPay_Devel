/**
 * Main's Eor - WorkList view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.worklist.WorkList', {
	extend : 'Ext.container.Container',
	xtype : 'eor-worklist',
	title : 'Work List',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.eor.worklist.WorkListModel', 'CapsPay.view.mainview.eor.worklist.WorkListController', 'CapsPay.view.common.CustomForm'],
	controller : 'eor-worklist-viewctrl',
	viewModel : {
		type : 'eor-worklist-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'workListGrid',
	formReference : 'workListForm',
	// End
	layout : {
		type : 'border'
	},
	items : [{
		region : 'center',
		xtype : 'grid',
		cls: 'custom-gridPerformance',
		reference : 'invoiceGroupListGrid',
		enableGridFilter : false,
		dockedItems : [{
			xtype : 'form',
			border : false,
			bodyPadding : 5,
			dock : 'top',
			layout : 'column',
			reference : 'panelWorkListSearch',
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
				maxWidth : 300,
				defaults : {
					labelWidth : 50,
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
						store : '{officeComboList}'
					},
					reference : 'cmbInvoiceOffice',
					name : 'officeId'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Client',
					valueField : 'clientId',
					displayField : 'clientName',
					listConfig : {
						minWidth : 300
					},
					queryMode : 'local',
					bind : {
						store : '{clientComboList}'
					},
					itemId : 'clientCombo',
					reference : 'clientCombo',
					listeners : {
						select : 'onClientSelect',
						specialkey : 'onClientEnter',
						blur : 'onBlur'
					},
					name : 'clientId'
				}]
			}, {
				columnWidth : .20,
				maxWidth : 300,
				defaults : {
					labelWidth : 60,
					labelSeparator : ''
				},
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Client Type',
					valueField : 'lookupId',
					displayField : 'value',
					reference : 'clientTypeCmb',
					queryMode : 'local',
					bind : {
						store : '{clientTypeComboList}'
					},
					name : 'clientTypeId'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Project',
					valueField : 'projectId',
					displayField : 'projectName',
					reference : 'projectCombo',
					listConfig : {
						minWidth : 300
					},
					queryMode : 'local',
					bind : {
						store : '{projectComboList}'
					},
					name : 'projectId',
					listeners : {
						select : 'onProjectSelect'
					},
					name : 'projectId'
				}]
			}, {
				columnWidth : .15,
				maxWidth : 240,
				defaults : {
					labelWidth : 60,
					labelSeparator : ''
				},
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Coordinator',
					valueField : 'securityUserId',
					reference : 'coordinator',
					displayField : 'clientCoordinatorName',
					queryMode : 'local',
					listConfig : {
						minWidth : 150
					},
					bind : {
						store : '{coordinatorComboList}'
					},
					name : 'securityUserId'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Batch',
					valueField : 'batchId',
					reference : 'batchCombo',
					displayField : 'batchId',
					listConfig : {
						minWidth : 100
					},
					queryMode : 'local',
					bind : {
						store : '{batchComboList}'
					},
					name : 'batchId'
				}]
			}, {
				columnWidth : .15,
				maxWidth : 240,
				defaults : {
					labelWidth : 50,
					labelSeparator : ''
				},
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Status',
					valueField : 'statusId',
					reference : 'status',
					displayField : 'statusValue',
					listConfig : {
						minWidth : 250
					},
					queryMode : 'local',
					bind : {
						store : '{batchStatusList}'
					},
					name : 'batchStatus'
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
					fieldLabel : 'From Due Date',
					reference : 'fromDueDate',
					format : Helper.getDefaultDateFormat(),
					name : 'fromDueDate',
					reference : 'fromDueDate'
				}, {
					xtype : 'datefield',
					fieldLabel : 'To Due Date',
					reference : 'toDueDate',
					format : Helper.getDefaultDateFormat(),
					name : 'toDueDate',
					reference : 'toDueDate'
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
					handler : 'onSearchBtnClick'
				}]
			}],
			bbar : [{
				xtype : 'button',
				text : 'Save',
				iconCls : 'save-icon',
				listeners : {
					click : 'onSaveBtnClick'
				}
			}, {
				xtype : 'button',
				text : 'Clear',
				listeners : {
					click : 'onClearBtnClick'
				}
			}, {
				xtype : 'button',
				text : 'Refresh',
				iconCls : 'x-fa fa-refresh color-green small-btn-font-size',
				listeners : {
					click : 'onRefreshBtnClick'
				}
			}, {
				xtype : 'button',
				text : 'Export to Excel',
				listeners : {
					click : 'onExportExcelBtnClick'
				}
			}]
		}],
//		selType : 'cellmodel',
		plugins : [{
			ptype : 'cellediting',
			clicksToEdit : 1,
			pluginId : 'cellediting',
			listeners : {
				beforeedit : 'onGridEditorBeforeEdit',
				edit : 'onGridEditorEdit'
			}
		}],
		columns : [{
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'Office',
			width : 60,
			reference : 'officeNameColumn',
			dataIndex : 'officeName'
		}, {
			text : 'Coordinator',
			minWidth : 120,
			reference : 'coordinatorNameColumn',
			dataIndex : 'coordinatorName'
		}, {
			text : 'Client',
			minWidth : 180,
			flex : 1,
			reference : 'clientNameColumn',
			dataIndex : 'clientName'
		}, {
			text : 'Project',
			minWidth : 180,
			flex : 1,
			reference : 'projectNameColumn',
			dataIndex : 'projectName'
		}, {
			text : 'Batch',
			width : 70,
			hidden : false,
			dataIndex : 'batchId'
		}, {
			text : 'Due Date',
			width : 85,
			hidden : false,
			dataIndex : 'dueDate'
		}, {
			text : 'Batch Arrival Time',
			width : 100,
			hidden : false,
			dataIndex : 'batchArrivalDate'
		}, {
			text : 'Work Start Date',
			width : 100,
			hidden : false,
			dataIndex : 'workStartDate'
		}, {
			text : '# of TC',
			width : 70,
			hidden : false,
			dataIndex : 'numberOfTimecards'
		}, {
	        xtype: 'checkcolumn',
	        dataIndex: 'isMasterfiled',
	        text: 'Masterfiled',
	        width : 90,
			hidden : false,
	        listeners: {
	            checkchange: 'onCheckColumnMasterfiled'
	        }
	    }, {
			text : 'Masterfiled Updated By',
			width : 90,
			hidden : false,
			dataIndex : 'masterfiledUpdatedUser'
		}, {
	        xtype: 'checkcolumn',
	        dataIndex: 'isKeyed',
	        text: 'Checked/Keyed',
	        width : 105,
			hidden : false,
	        listeners: {
	            checkchange: 'onCheckColumnKeyed'
	        }
	    }, {
			text : 'Checked/Keyed Updated By',
			width : 105,
			hidden : false,
			dataIndex : 'keyedUpdatedUser'
		}, {
	        xtype: 'checkcolumn',
	        dataIndex: 'isAuditSent',
	        text: 'Audit Sent',
	        width : 80,
			hidden : false,
	        listeners: {
	            checkchange: 'onCheckColumnAuditSent'
	        }
	    }, {
			text : 'Audit Sent On',
			width : 100,
			hidden : false,
			dataIndex : 'auditSent',
			editor : {
				xtype : 'datefield',
				name : 'auditSent',
				format : Helper.getDefaultDateFormat()
			}
		}, {
	        xtype: 'checkcolumn',
	        dataIndex: 'isFollowedUp',
	        text: 'Followed Up',
	        width : 90,
			hidden : false,
	        listeners: {
	            checkchange: 'onCheckColumnFollowedUp'
	        }
	    }, {
			text : 'Followed Up On',
			width : 100,
			hidden : false,
			dataIndex : 'followedUp',
			editor : {
				xtype : 'datefield',
				name : 'followedUp',
				format : Helper.getDefaultDateFormat()
			}
		}, {
			text : 'Batch Status',
			width : 100,
			hidden : false,
			dataIndex : 'batchStatus'
		}, {
			text : 'Notes',
			width : 300,
			hidden : false,
			dataIndex : 'notes',
			editor : {
				xtype : 'textfield',
				name : 'notes',
				maxLength : 100
			}
		}],
		bind : {
			store : '{workListDetails}'
		},
		flex : 3
	}]
});