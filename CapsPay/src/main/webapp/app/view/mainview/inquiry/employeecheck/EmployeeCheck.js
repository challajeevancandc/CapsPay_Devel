/**
 * Main's inquiry - EmployeeCheck view
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.mainview.inquiry.employeecheck.EmployeeCheck', {
	extend : 'Ext.container.Container',
	xtype : 'inquiry-employeecheck',
	title : 'EmployeeCheck',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.inquiry.employeecheck.EmployeeCheckModel', 'CapsPay.view.mainview.inquiry.employeecheck.EmployeeCheckController', 'CapsPay.view.common.CustomForm'],
	controller : 'inquiry-employeecheck-viewctrl',
	viewModel : {
		type : 'inquiry-employeecheck-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'employeeCheckGrid',
	formReference : 'employeeCheckForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [
	{
		region : 'north',
		xtype : 'form',
		reference : 'empCheckForm',
		modelName : 'CapsPay.model.inquiry.EmployeeCheck',
		layout : 'column',
		bodyPadding : 5,
		items : [
		// ////////////////////////////First column starts here //////////////////////////////////////////
		{
			columnWidth : 0.40,
			xtype : 'container',
			maxWidth : 400,
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			items : [{
				xtype : 'fieldcontainer',
				fieldDefaults : {
					labelSeparator : ''
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					columnWidth : .40,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'searchType',
					displayField : 'searchBy',
					reference : 'empSearchCombo',
					value : 'SSN',
					queryMode : 'local',
					forceSelection : true,
					bind : {
						store : '{eorEmployeeSearchComboList}'
					},
					listConfig : {
						minWidth : 300
					},
					name : '',
					listeners : {
						change : 'onEmpSearchComboSelect'
					}
				}, {
					columnWidth : .25,
					xtype : 'textfield',
					margin : '0 0 0 10',
					reference : 'txtSSN',
					width : '100%',
					maxWidth : 100,
					name : 'ssn',
					maskType : 'ssn',
					maskRe : /[+0-9]/,
					listeners : {
						specialkey : 'onEnterKeyPressed'
					}
				}, {
					columnWidth : .25,
					xtype : 'customtextfield',
					margin : '0 0 0 10',
					reference : 'txtEmployee',
					hidden : true,
					width : '100%',
					maxWidth : 100,
					name : '',
					listeners : {
						specialkey : 'onEnterKeyPressed'
					}
				}, {
					columnWidth : .25,
					xtype : 'customtextfield',
					margin : '0 0 0 10',
					reference : 'txtEmployee1',
					hidden : true,
					width : '100%',
					maxWidth : 100,
					name : '',
					listeners : {
						specialkey : 'onEnterKeyPressed'
					}
				}, {
					columnWidth : .30,
					xtype : 'combo',
					selectOnFocus : true,
					hidden : true,
					margin : '0 0 0 10',
					//fieldLabel : 'Customer Num',
					//labelWidth : 60,
					valueField : 'clientId',
					displayField : 'amCustomerNum',
					itemId : 'customerNumCombo',
					reference : 'customerNumCombo',
					emptyText : 'Enter minimum 4 Chars',
					maxValue : 6,
					hideTrigger : true,
					name : '',
					listConfig : {
						minWidth :60
					},
					queryMode : 'local',
					bind : {
						store : '{eorEmployeeCustomerNum}'
					},
					listeners : {
						specialkey : 'onCustomerNumSearch',
						select : 'onEorEmployeeCustomerNumSelect'
					}
				}]
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				margin : '-5 0 0 0',
				style : 'visibility:hidden;',
				fieldDefaults : {
					labelSeparator : ''
				}
			}, {
				xtype : 'hiddenfield',
				margin : '0 0 0 10',
				reference : 'txtEorEmployeeId',
				width : '100%',
				maxWidth : 100,
				name : 'eorEmployeeId'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Check #',
				width : '100%',
				maxWidth : 200,
				labelWidth : 80,
				labelSeparator : '',
				reference : 'checkNum',
				name : 'checkNumber',
				listeners : {
					specialkey : 'onEnterClick'
				}
			}, {
				xtype : 'tbspacer',
				height : 7
			}, {
				xtype : 'radiogroup',
				width : '100%',
				fieldLabel : '',
				margin : '25 0 0 -3',
				layout : 'hbox',
				items : [{
					boxLabel : 'All Checks',
					name : 'checks',
					inputValue : 'allChecks',
					checked : true
				}, {
					boxLabel : 'Active Checks',
					name : 'checks',
					margin : '0 0 0 10',
					inputValue : 'activeChecks'
				}, {
					boxLabel : 'Voided Checks',
					name : 'checks',
					margin : '0 0 0 10',
					inputValue : 'voidedChecks'
				}],
				listeners : {
					change : 'onDataSelect'
				}
			}]
		},

		// ////////////////////////////Second column starts here //////////////////////////////////////////
		{
			columnWidth : 0.60,
			xtype : 'container',
			margin : '0 0 0 10',
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			items : [{
				xtype : 'container',
				layout : 'column',
				items : [{
					columnWidth : 1.0,
					maxWidth : 320,
					xtype : 'fieldcontainer',
					layout : 'vbox',
					defaults : {
						xtype : 'combo'
					},
					items : [{
						xtype : 'displayfield',
						fieldLabel : 'Current Employee',
						labelWidth : 120,
						reference : 'dspCurrentEmployee',
						name : 'currentEmployee'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Current Corporation',
						labelWidth : 120,
						margin : '-5 0 0 0',
						reference : 'dspCurrentCorporation',
						name : 'currentCorporation'
					}]
				}, {
					width : 300,
					margin : '0 0 0 10',
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Drill Down to',
					labelWidth : 80,
					valueField : 'drillId',
					displayField : 'drillIdDescription',
					reference : 'drillIdCmb',
					value : '1',
					queryMode : 'local',
					forceSelection : true,
					bind : {
						store : '{drillIdComboList}'
					},
					name : 'drillId'
				}]
			}, {
				xtype : 'fieldcontainer',
				fieldLabel : 'Check Date',
				cls : 'fieldContainerCls',
				labelWidth : 120,
				fieldDefaults : {
					labelSeparator : ''
				},
				layout : 'hbox',
				items : [{
					xtype : 'checkbox',
					width : 20,
					inputValue : 1,
					uncheckedValue : 0,
					checked : true,
					fieldLabel : 'All',
					name : 'isCheckDate',
					labelAlign : 'top',
					reference : 'cbCheckDate',
					listeners : {
						change : 'onCheckDateChange'
					}
				}, {
					xtype : 'datefield',
					bind : {
						disabled : '{cbCheckDate.checked}'
					},
					width : 100,
					disabled : true,
					format : Helper.getDefaultDateFormat(),
					fieldLabel : 'From',
					labelAlign : 'top',
					padding : '0 0 0 5',
					reference : 'fromCheckDate',
					name : 'checkDateFrom',
					listeners : {
						specialkey : 'onEnterClick'
					}
				}, {
					xtype : 'datefield',
					bind : {
						disabled : '{cbCheckDate.checked}'
					},
					width : 100,
					disabled : true,
					format : Helper.getDefaultDateFormat(),
					fieldLabel : 'To',
					labelAlign : 'top',
					padding : '0 0 0 10',
					reference : 'toCheckDate',
					name : 'checkDateTo',
					listeners : {
						specialkey : 'onEnterClick'
					}
				}]
			}, {
				xtype : 'radiogroup',
				defaultType : 'radiofield',
				cls : 'empCheckRadio',
				margin : '0 0 0 -3',
				defaults : {
					width : 40,
					labelSeparator : ''
				},
				layout : 'hbox',
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					labelWidth : 115,
					fieldLabel : 'Tax Year',
					width : 200,
					labelWidth : 120,
					valueField : 'yearId',
					displayField : 'yearValue',
					queryMode : 'local',
					name : 'taxYear',
					value : Helper.CURRENT_YEAR,
					bind : {
						store : '{taxYearList}'
					},
					listeners : {
						select : 'onDataSelect'
					}
				}, {
					boxLabel : 'YTD',
					name : 'taxCalPeriod',
					margin : '0 0 0 5',
					checked : true,
					inputValue : 5,
					maxWidth : 50
				}, {
					xtype : 'displayfield',
					width : null,
					labelWidth : 25,
					margin : '0 0 0 10',
					fieldLabel : 'QTR:'
				}, {
					boxLabel : '1st',
					name : 'taxCalPeriod',
					margin : '0 0 0 10',
					inputValue : 1
				}, {
					boxLabel : '2nd',
					name : 'taxCalPeriod',
					inputValue : 2,
					margin : '0 0 0 10'
				}, {
					boxLabel : '3rd',
					name : 'taxCalPeriod',
					margin : '0 0 0 10',
					inputValue : 3
				}, {
					boxLabel : '4th',
					name : 'taxCalPeriod',
					margin : '0 0 0 10',
					inputValue : 4
				}],
				listeners : {
					change : 'onDataSelect'
				}
			}, {
				xtype : 'container',
				items : [{
					xtype : 'button',
					text : 'Check Stub',
					listeners : {
						click : 'onCheckStubBtnClick'
					}
				}, {
					xtype : 'button',
					text : 'Create Stop Payment',
					reference : 'createStopPaymentBtn',
					disabled : true,
					margin : '0 0 0 10',
					listeners : {
						click : 'onCreateStopPaymentBtnClick'
					}
				}]
			}]
		}],
		bbar : [{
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
		}]
	},
	/* List Grid starts here */
	{
		xtype : 'customgrid',
		region : 'center',
		reference : 'employeeCheckGrid',
		enablePaging : {
			storeName : '{employeeCheckList}'
		},
		viewConfig : {
			enableTextSelection : true
		},
		dockedItems : [{
			xtype : 'toolbar',
			dock : 'bottom',
			style : 'background-color:white;',
			layout : {
				pack : 'left'
			},
			items : [{
				xtype : 'displayfield',
				reference : 'paidAmmount',
				fieldLabel : 'Paid Amount'
			}]
		}],
		columns : [{
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'EorEmployeeId',
			dataIndex : 'eorEmployeeId',
			minWidth : 80,
			hidden : true
		}, {
			text : 'ProjectId',
			dataIndex : 'projectId',
			minWidth : 60,
			hidden : true
		}, {
			text : 'ClientId',
			dataIndex : 'clientId',
			minWidth : 60,
			hidden : true
		}, {
			text : 'Check #',
			dataIndex : 'checkNumber',
			minWidth : 60
		}, {
			text : 'Bank #',
			dataIndex : 'bankNumber',
			minWidth : 60
		}, {
			text : 'Check Date',
			dataIndex : 'checkDate',
			minWidth : 100
		}, {
			text : 'Start Date',
			dataIndex : 'startDate',
			minWidth : 100
		}, {
			text : 'End Date',
			dataIndex : 'endDate',
			minWidth : 90
		}, {
			text : 'Check Amount',
			dataIndex : 'checkAmount',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			minWidth : 110
		}, {
			text : 'EFT Amount',
			dataIndex : 'eftAmount',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			minWidth : 90
		}, {
			text : 'Paid',
			dataIndex : 'paid',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			minWidth : 30
		}, {
			text : 'Cleared Date',
			dataIndex : 'postDate',
			minWidth : 100
		}, {
			text : 'Voided',
			dataIndex : 'voided',
			flex : 1,
			minWidth : 60
		}, {
			text : 'Void Date',
			dataIndex : 'voidDate',
			flex : 1,
			minWidth : 100
		}, {
			text : 'Check Status',
			dataIndex : 'checkStatus',
			flex : 1,
			minWidth : 120
		}, {
			text : 'Stop Date',
			dataIndex : 'stopDate',
			flex : 1,
			minWidth : 150
		}, {
			text : 'Stop Payment Status',
			dataIndex : 'stopPaymentStatus',
			flex : 1,
			minWidth : 150
		}, {
			text : 'Tax State',
			dataIndex : 'taxState',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Taxable Amount',
			dataIndex : 'taxAmount',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			minWidth : 120
		}, {
			text : 'Nontax Amount',
			dataIndex : 'nontaxAmount',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			minWidth : 120
		}, {
			text : 'Check Type',
			dataIndex : 'checkType',
			minWidth : 60
		}, {
			text : 'Batch #',
			dataIndex : 'batchId',
			minWidth : 60
		}, {
			text : 'Invoice #',
			dataIndex : 'invoiceNumber',
			minWidth : 100
		}, {
			text : 'Payment Type',
			dataIndex : 'paymentType',
			minWidth : 120,
			hidden : true
		}, {
			text : 'File Reference Id',
			dataIndex : 'fileRefId',
			minWidth : 20,
			hidden : true
		}],
		bind : {
			store : '{employeeCheckList}'
		},
		listeners : {
			itemdblclick : 'openFormrDetails',
			itemclick : 'onGridRecordSelect'
		},
		flex : 1,
		split : true
	}],
	listeners : {
		afterrender : 'onEmployeeCheckRender'
	}
});