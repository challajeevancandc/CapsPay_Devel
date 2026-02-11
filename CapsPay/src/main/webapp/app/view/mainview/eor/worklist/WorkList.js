/**
 * Main's Eor - WorkList view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.worklist.WorkList', {
	extend : 'Ext.container.Container',
	xtype : 'eor-worklist',
	title : 'Work List',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.eor.worklist.WorkListModel', 'CapsPay.view.mainview.eor.worklist.WorkListController', 'CapsPay.view.common.CustomForm', 'Ext.grid.plugin.RowExpander', 'CapsPay.model.eor.WorkListHistory'],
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
		reference : 'workListGrid',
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
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Client Parent',
					valueField : 'clientId',
					displayField : 'clientCustomerName',
					reference : 'clientParentCombo',
					listConfig : {
						minWidth : 300
					},
					queryMode : 'local',
					bind : {
						store : '{clientParentComboList}'
					},
					name : 'clientParentId'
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
					listeners : {
						select : 'onProjectSelect'
					},
					name : 'projectId'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Last Updated By',
					labelWidth : 61,
					valueField : 'updateUser',
					itemId : 'lastUpdatedBy',
					reference : 'lastUpdatedBy',
					displayField : 'userId',
					emptyText : 'Enter minimum 3 Chars',
					hideTrigger : true,
					listConfig : {
						minWidth :5
					},
					queryMode : 'local',
					bind : {
						store : '{batchesLastUpdatedByList}'
					},
					listeners : {
						specialkey : 'onLastUpdatedByEnter' 
					},
					name : 'updateUser'
				}]
			}, {
				columnWidth : .20,
				maxWidth : 240,
				defaults : {
					labelWidth : 70,
					labelSeparator : ''
				},
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Project Type',
					valueField : 'contractTypeId',
					reference : 'projectType',
					displayField : 'contractType',
					queryMode : 'local',
					listConfig : {
						minWidth : 150
					},
					bind : {
						store : '{projectTypeList}'
					},
					name : 'contractTypeId'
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
				}, {
					xtype : 'datefield',
					fieldLabel : 'Check Print Date',
					format : Helper.getDefaultDateFormat(),
					name : 'checkPrintDate',
					reference : 'checkPrintDate'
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
					fieldLabel : 'Status',
					plugins: ['statusComboBoxSelectAll'],
					valueField : 'statusId',
					reference : 'status',
					displayField : 'statusValue',
					multiSelect: true,
					displayTpl: '<tpl for=".">' +
		            '{statusValue}' +
		            '<tpl if="xindex < xcount">, </tpl>' +
		            '</tpl>',
					listConfig : {
						minWidth : 300,
						itemTpl: '<div class="x-combo-list-item"><img src="' + Ext.BLANK_IMAGE_URL + '" class="chkCombo-default-icon chkCombo" /> {statusValue} </div>'
					},
					queryMode : 'local',
					bind : {
						store : '{batchStatusList}'
					},
					name : 'batchStatus'
				}, {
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
				},{
					xtype : 'checkbox',
					fieldLabel : 'To Include Additional',
					reference : 'isToIncludeAdditional',
					name : 'isToIncludeAdditional',
					inputValue: 1,
					uncheckedValue: 0,
					checked : false,
					listeners : {
						change : 'onIncludeAdditionalChange'
					}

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
			}, {
				xtype : 'button',
				text : 'Save Page View',
				reference : 'savePageViewRef',
				listeners : {
					click : 'onSavePageViewBtnClick'
				}
			}, {
				xtype : 'button',
				text : 'Default Page View',
				reference : 'defaultPageViewRef',
				listeners : {
					click : 'onDefaultPageViewBtnClick'
				}
			}, {
				xtype : 'button',
				text : 'Batch Cover Sheet',
				reference : 'batchCoverSheetRef',
				listeners : {
					click : 'onBatchCoverSheetBtnClick'
				}
			}]
		}, {
			xtype : 'toolbar',
			dock : 'bottom',
			layout : 'hbox',
			style : 'background-color:white;',
			padding : '5 0 0 0',
			items : [{
				xtype : 'displayfield',
				margin : '0 0 0 30',
				reference : 'dspSearchMessage'
			}, '->', {
				xtype : 'displayfield',
				labelStyle : 'font-weight : bold',
				labelWidth : 80,
				value : '0',
				fieldLabel : 'Total Batches',
				reference : 'dspTotalBatches'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Total Timecards',
				labelStyle : 'font-weight : bold',
				labelWidth : 100,
				margin : '0 0 0 30',
				value : '0',
				reference : 'dspTotalTimecards'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Total Gross',
				labelStyle : 'font-weight : bold',
				labelWidth : 80,
				margin : '0 0 0 30',
				value : '0.00',
				reference : 'dspTotalGross'
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 40'
			}]
		}],
		plugins : [{
			ptype : 'cellediting',
			clicksToEdit : 1,
			pluginId : 'cellediting',
			listeners : {
				beforeedit : 'onGridEditorBeforeEdit',
				edit : 'onGridEditorEdit'
			}
		}, {
            ptype: 'rowexpander',
            expandOnDblClick : false,
            rowBodyTpl : '<div class="worklist-history-rowexpander"></div>',
            toggleRow : function (rowIdx, record) {
            	var rowNode = this.view.getNode(rowIdx), 
            	row = Ext.get(rowNode), 
            	nextBd = Ext.get(row).down(this.rowBodyTrSelector), 
            	hiddenCls = this.rowBodyHiddenCls, 
            	record = this.view.getRecord(rowNode);
				grid = this.getCmp();
				var templateBody = Ext.get(row).down('.worklist-history-rowexpander');
				templateBody.id = 'workList_HistoryGrid_Row-' + record.get('batchId');
				if (row.hasCls(this.rowCollapsedCls)) {
					row.removeCls(this.rowCollapsedCls);
                    nextBd.removeCls(hiddenCls);
                    if (grid.getStore().getAt(rowIdx).dirty && rowNode.isDirty != undefined && !rowNode.isDirty) {
                    	rowNode.isDirty = true;
                		delete rowNode.grid;
                	} else if (!grid.getStore().getAt(rowIdx).dirty && rowNode.isDirty != undefined && rowNode.isDirty) {
                		delete rowNode.isDirty;
                		delete rowNode.grid;
                	}
                    if (record.get('workListHistoryDto').length > 0) {
	                    if (rowNode.grid == undefined) {
	                    	var grid1 = Ext.create('Ext.grid.Panel', {
	                    		renderTo: templateBody,
	                            requires: ['CapsPay.model.eor.WorkListHistory'],
	                            enableColumnHide : false,
	                            columnLines: false,
	                            border:true,
	                            width : '75%',
	                            autoHeight: true,
	                            frame: false,
	                            columns: [{
	                            	dataIndex: 'isMasterfiled',
	                            	text: 'Masterfiled',
	                            	align:'center',
	                            	sortable : false,
	                            	width : 85
	                            }, {
	                            	text : 'Masterfiled Updated By',
	                            	width : 90,
	                            	sortable : false,
	                            	dataIndex : 'masterfiledUpdatedUser'
	                            }, {
	                            	text : 'Masterfiled Updated On',
	                            	width : 100,
	                            	sortable : false,
	                            	dataIndex : 'masterfiledUpdatedOn'
	                            }, {
	                            	dataIndex: 'isKeyed',
	                            	text: 'Checked/Keyed',
	                            	align:'center',
	                            	sortable : false,
	                            	width : 90
	                            }, {
	                            	text : 'Checked/Keyed Updated By',
	                            	width : 105,
	                            	sortable : false,
	                            	dataIndex : 'keyedUpdatedUser'
	                            }, {
	                            	text : 'Checked/Keyed Updated On',
	                            	width : 100,
	                            	sortable : false,
	                            	dataIndex : 'keyedUpdatedOn'
	                            }, {
	                            	dataIndex: 'isQCQA',
	                            	text: 'QC/QA',
	                            	align:'center',
	                            	sortable : false,
	                            	width : 60
	                            }, {
	                            	text : 'QC/QA Updated By',
	                            	width : 90,
	                            	sortable : false,
	                            	dataIndex : 'qcqaUpdatedUser'
	                            }, {
	                            	text : 'QC/QA Updated On',
	                            	width : 100,
	                            	sortable : false,
	                            	dataIndex : 'qcqaUpdatedOn'
	                            }, {
	                            	dataIndex: 'isAuditSent',
	                            	text: 'Audit Sent',
	                            	align:'center',
	                            	sortable : false,
	                            	width : 80
	                            }, {
	                            	text : 'Audit Sent On',
	                            	width : 100,
	                            	sortable : false,
	                            	dataIndex : 'auditSent'
	                            }, {
	                            	text : 'Audit Sent Time',
	                            	width : 100,
	                            	sortable : false,
	                            	dataIndex : 'auditSentTime'
	                            }, {
	                            	text : 'Audit Sent Updated On',
	                            	width : 100,
	                            	sortable : false,
	                            	dataIndex : 'auditSentUpdatedOn'
	                            }, {
	                            	dataIndex: 'isFollowedUp',
	                            	text: 'Followed Up',
	                            	align:'center',
	                            	sortable : false,
	                            	width : 80
	                            }, {
	                            	text : 'Followed Up On',
	                            	width : 100,
	                            	sortable : false,
	                            	dataIndex : 'followedUp'
	                            }, {
	                            	text : 'Followed Up Updated On',
	                            	width : 100,
	                            	sortable : false,
	                            	dataIndex : 'followedUpUpdatedOn'
	                            }, {
	                            	dataIndex: 'isClientApproved',
	                            	text: 'Client Approved',
	                            	align:'center',
	                            	sortable : false,
	                            	width : 80
	                            }, {
	                            	text : 'Client Approved On',
	                            	width : 100,
	                            	sortable : false,
	                            	dataIndex : 'clientApprovedOn'
	                            }, {
	                            	text : 'Client Approved Updated On',
	                            	width : 100,
	                            	sortable : false,
	                            	dataIndex : 'clientApprovedUpdatedOn'
	                            }, {
	                            	text : 'Notes',
	                            	width : 350,
	                            	sortable : false,
	                            	dataIndex : 'notes'
	                            }],
	                            store : {
	                            	model : 'CapsPay.model.eor.WorkListHistory'
	                            }
	                        });
	                    	rowNode.grid = grid1;
	                    	if (grid.getStore().getAt(rowIdx).dirty) {
	                    		rowNode.isDirty = true;
	                    	} else {
	                    		rowNode.isDirty = false;
	                    	}
	                    	grid1.getStore().loadData(record.get('workListHistoryDto'));
	                    	grid1.getEl().swallowEvent([ 'mousedown', 'mouseup', 'contextmenu', 'mouseover', 'mouseout', 
	                    		'mousemove', 'click', 'dblclick' ,'focus', 'focusenter', 'focuschange']);
	                    }
                    } else {
                    	if (rowNode.grid == undefined) {
	                    	var grid1 = Ext.create('Ext.Component', {
	                    		renderTo: templateBody,
	                    		html: '<p><h3>&nbsp;&nbsp;&nbsp;No Work List History Data Found.</h3></p>'
	                    	});
	                    	rowNode.grid = grid1;
	                    	if (grid.getStore().getAt(rowIdx).dirty) {
	                    		rowNode.isDirty = true;
	                    	} else {
	                    		rowNode.isDirty = false;
	                    	}
                    	}
                    }
				} else {
					row.addCls(this.rowCollapsedCls);
		            nextBd.addCls(this.rowBodyHiddenCls);
				}
            }
        }],
		viewConfig : {
			// based upon Due date change the row color of grid row
			getRowClass : function(record, rowIndex, rowParams, store) {
				
				if(record.get('batchStatus') != null && (record.get('batchStatus') == "Submitted" || record.get('batchStatus') == "Submitted/ETC")){
                	return 'bw-grid-worklist-purple-cp';
                }
				if (record.get('checkPrintDate') != null
						&& record.get('checkPrintDate') < Ext.util.Format.date(new Date(), Helper.getDefaultDateFormat())) {
					return 'bw-grid-worklist-cp';
				}
			}
		},
		columns : [{
			text : 'Office',
			width : 60,
			reference : 'officeNameColumn',
			dataIndex : 'officeName',
			hidden: true
		}, {
			text : 'Batch Status',
			width : 100,
			hidden : false,
			dataIndex : 'batchStatus'
		}, {
			text : 'Batch Arrival Time',
			width : 100,
			hidden : false,
			dataIndex : 'batchArrivalDate'
		}, {
			text : 'Batch',
			width : 70,
			hidden : false,
			dataIndex : 'batchId'
		}, {
			text : 'Batch Description',
			width : 200,
			hidden : true,
			dataIndex : 'batchDescription'
		}, {
			text : 'Batch Source',
			width : 140,
			hidden : false,
			dataIndex : 'batchSource'
		}, {
			text: 'Coordinator',
			width: 120,
			reference: 'coordinatorNameColumn',
			dataIndex: 'coordinatorName'
		},{
			text : 'Additional Coordinator',
			width : 100,
			hidden : true,
			reference : 'additionalCoordinatorColumn',
			dataIndex : 'additionalCoordinatorName'
		},{
			text : 'Client Number',
			width : 70,
			hidden : false,
			dataIndex : 'amCustomerNum'
		}, {
			text : 'Project',
			width : 180,
			reference : 'projectNameColumn',
			dataIndex : 'projectName'
		}, {
			text : 'Due Date',
			width : 85,
			hidden : false,
			dataIndex : 'dueDate'
		}, {
			text : 'Check Print Date',
			width : 110,
			hidden : false,
			dataIndex : 'checkPrintDate'
		}, {
			text : 'Client Req Deposit Date',
			width : 100,
			hidden : false,
			dataIndex : 'clientReqCheckDate'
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
		},{
			text : 'Notes',
			width : 175,
			hidden : false,
			dataIndex : 'notes',
			reference : 'notesColumn',
			editor : {
				xtype : 'textareafield',
				name : 'notes',
				height : 20,
				maxLength : 200
			}
		}, {
			text : 'Client',
			width : 180,
//			flex : 1,
			reference : 'clientNameColumn',
			dataIndex : 'clientName'
		}, {
			text : 'Total Gross',
			width : 90,
			hidden : false,
			dataIndex : 'batchTotalGross',
			renderer : Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'Last Updated By',
			width : 90,
			hidden : false,
			dataIndex : 'userId'
		}, {
	        xtype: 'checkcolumn',
	        dataIndex: 'isMasterfiled',
	        text: 'Masterfiled',
	        reference : 'masterfiledColumn',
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
	        reference : 'checkedKeyedColumn',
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
	        dataIndex: 'isQCQA',
	        text: 'QC/QA',
	        reference : 'qcqaColumn',
	        width : 60,
			hidden : false,
	        listeners: {
	            checkchange: 'onCheckColumnQCQA'
	        }
	    }, {
			text : 'QC/QA Updated By',
			width : 90,
			hidden : false,
			dataIndex : 'qcqaUpdatedUser'
		}, {
	        xtype: 'checkcolumn',
	        dataIndex: 'isAuditSent',
	        text: 'Audit Sent',
	        reference : 'auditSentColumn',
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
			reference : 'auditSentOnColumn',
			editor : {
				xtype : 'datefield',
				name : 'auditSent',
				format : Helper.getDefaultDateFormat()
			}
		}, {
			text : 'Audit Sent Time',
			width : 110,
			hidden : false,
			dataIndex : 'auditSentTime',
			reference : 'auditSentTime',
			editor : {
				xtype : 'customtextfield',
			    //regex: /^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$/,
			    invalidText: 'Must be a full hour in format "HH:MM".',
				format : 'H:i'
			}
		}, {
	        xtype: 'checkcolumn',
	        dataIndex: 'isFollowedUp',
	        text: 'Followed Up',
	        reference : 'followedUpColumn',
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
			reference : 'followedUpOnColumn',
			editor : {
				xtype : 'datefield',
				name : 'followedUp',
				format : Helper.getDefaultDateFormat()
			}
		}, {
	        xtype: 'checkcolumn',
	        dataIndex: 'isClientApproved',
	        text: 'Client Approved',
	        reference : 'clientApprovedColumn',
	        width : 90,
			hidden : false,
	        listeners: {
	            checkchange: 'onCheckColumnClientApproved'
	        }
	    }, {
			text : 'Client Approved On',
			width : 100,
			hidden : false,
			dataIndex : 'clientApprovedOn',
			reference : 'clientApprovedOnColumn',
			editor : {
				xtype : 'datefield',
				name : 'clientApprovedOn',
				format : Helper.getDefaultDateFormat()
			}
		}, {
			text : 'Approval Status',
			width : 160,
			hidden : false,
			dataIndex : 'approvalStatus'
		}],
		bind : {
			store : '{workListDetails}'
		},
		flex : 3,
		listeners : {
			itemdblclick : 'openBatchTimeCardDetail',
			afterrender : 'afterWorkListRender'
		}
	}]
});