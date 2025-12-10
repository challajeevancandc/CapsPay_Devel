/**
 * Main's inquiry - Employee view
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.mainview.inquiry.employee.Employee', {
	extend : 'Ext.container.Container',
	xtype : 'inquiry-employee',
	title : 'Employee',
	requires : [ 'Ext.container.Container',	'CapsPay.view.mainview.inquiry.employee.EmployeeModel',	'CapsPay.view.mainview.inquiry.employee.EmployeeController', 'CapsPay.view.common.CustomForm' ],
	controller : 'inquiry-employee-viewctrl',
	viewModel : {
		type : 'inquiry-employee-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'employeeGrid',
	formReference : 'employeeForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'north',
		xtype : 'form',
		reference : 'employeeSearchForm',
		layout : 'column',
		fieldDefaults : {
			labelSeparator : ''
		},
		items : [
		/*First column starts here*/
		{
			columnWidth : 0.50,
			xtype : 'container',
			margin : '5 0 0 10',
			maxWidth : 430,
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			items : [{
				xtype : 'fieldcontainer',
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
				}]
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				margin : '-5 0 0 0',
				style : 'visibility:hidden;'
			}, {
				xtype : 'hiddenfield',
				margin : '0 0 0 10',
				reference : 'txtEorEmployeeId',
				width : '100%',
				maxWidth : 100,
				name : 'eorEmployeeId'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Client',
				valueField : 'clientId',
				displayField : 'clientName',
				reference : 'clientCmb',
				queryMode : 'local',
				width : '100%',
				maxWidth : 450,
				name : 'clientId',
				bind : {
					store : '{clientComboList}'
				},
				listeners : {
					select : 'onClientSelect',
					blur : 'onClientBlur'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Project #',
				valueField : 'projectId',
				displayField : 'projectName',
				queryMode : 'local',
				width : '100%',
				maxWidth : 450,
				reference : 'projectCmb',
				name : 'projectId',
				bind : {
					store : '{projectComboList}'
				},
				listeners : {
					select : 'onProjectSelect',
					blur : 'onProjectBlur'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Union #',
				valueField : 'unionLocalId',
				displayField : 'unionId',
				reference : 'unionCmb',
				queryMode : 'local',
				width : '100%',
				maxWidth : 300,
				name : 'unionLocalId',
				bind : {
					store : '{unionComboList}'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Perf Type',
				valueField : 'occupationCode',
				displayField : 'description',
				queryMode : 'local',
				reference : 'perfCmb',
				width : '100%',
				maxWidth : 300,
				name : 'occupationCode',
				bind : {
					store : '{performanceTypeCmb}'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'payTypeId',
				displayField : 'description',
				queryMode : 'local',
				fieldLabel : 'Pay Type',
				reference : 'payTypeCmbd',
				width : '100%',
				maxWidth : 300,
				name : 'payTypeId',
				bind : {
					store : '{payTypeCmb}'
				}
			}, {
				xtype : 'radiogroup',
				fieldLabel : 'Payment Status',
				name : 'paymentStatus',
				layout : 'hbox',
				items : [ {
					boxLabel : 'Both',
					name : 'paymentStatus',
					inputValue : 'Both',
					reference : 'bothPaymentRadioBtn',
					
				}, {
					boxLabel : 'Paid',
					name : 'paymentStatus',
					margin : '0 0 0 10',
					reference : 'paidPaymentRadioBtn',
					inputValue : 'Paid',
					checked : true
				}, {
					boxLabel : 'Unpaid',
					name : 'paymentStatus',
					margin : '0 0 0 10',
					reference : 'unPaidPaymentRadioBtn',
					inputValue : 'Unpaid'
				} ]
			} ]
		},
		/*Second column starts here*/
		{
			columnWidth : 0.60,
			xtype : 'container',
			margin : '5 0 0 10',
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
					maxWidth : 300,
					xtype : 'fieldcontainer',
					layout : 'vbox',
					defaults : {
						xtype : 'combo'
					},
					items : [{
						xtype : 'displayfield',
						fieldLabel : 'Current Employee',
						labelWidth : 120,
						name : 'employeeName',
						reference : 'dspCurrentEmployee'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Current Corporation',
						labelWidth : 120,
						margin : '-5 0 0 0',
						name : 'currentCorporation',
						reference : 'dspCurrentCorporation'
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
				xtype : 'combo',
				fieldLabel : 'Batch #',
				width : '100%',
				valueField : 'batchId',
				displayField : 'batchDescription',
				maxWidth : 400,
				labelWidth : 120,
				name : 'batchId',
				reference : 'batchCmb',
				queryMode : 'local',
				bind : {
					store : '{batchComboList}'
				},
				listeners : {
					select : 'onBatchSelect'
				}
			}, {
				xtype : 'fieldcontainer',
				layout : 'hbox',
				items : [ {
					xtype : 'customtextfield',
					fieldLabel : 'Check #',
					width : 250,
					labelWidth : 120,
					reference : 'checkNum',
					name : 'checkNumber'/*,
					listeners : { 
						specialkey : 'onEnterKeyPressedCheck'
					}*/
				}, {
					xtype : 'combo',
					fieldLabel : 'Consolidated By',
					margin : '0 0 0 10',
					width : 200,
					valueField : 'consolidateBy',
					displayField : 'consolidateByDescription',
					reference : 'consolidateByCmb',
					value : 'N',
					queryMode : 'local',
					forceSelection : true,
					bind : {
						store : '{consolidateByComboList}'
					},
					name : 'consolidateBy',
					listeners : {
						select : 'onSelectConsolidateBy'
					}
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					multiSelect: true,
					fieldLabel : 'Batch Type',
					margin : '0 0 0 10',
					labelWidth : 70,
					width : 280,
					valueField : 'batchType',
					displayField : 'batchTypeDesc',
					queryMode : 'local',
					forceSelection : true,
					listConfig : {
						minWidth : 150,
						getInnerTpl : function() {
							return '<div class="x-combo-list-item"><img src="' + Ext.BLANK_IMAGE_URL + '" class="chkCombo-default-icon chkCombo" /> {batchTypeDesc} </div>';
						}
					},
					bind : {
						store : '{batchTypeList}'
					},
					name : 'batchType'
				}]
			}, {
				xtype : 'fieldcontainer',
				fieldLabel : 'Work Start Date',
				labelWidth : 120,
				cls : 'fieldContainerCls',
				layout : 'hbox',
				labelSeparator : '',
				items : [{
					xtype : 'checkbox',
					width : 20,
					inputValue : 1,
					uncheckedValue : 0,
					checked : true,
					name : 'isAllWorkDates',
					fieldLabel : 'All',
					labelSeparator : '',
					labelAlign : 'top',
					reference : 'cbWorkStartDate',
					listeners : {
						change : 'onWorkStartDateChange'
					}
				}, {
					xtype : 'datefield',
					bind : {
						disabled : '{cbWorkStartDate.checked}'
					},
					disabled : true,
					width : 100,
					padding : '0 0 0 5',
					fieldLabel : 'From',
					labelSeparator : '',
					labelAlign : 'top',
					format : Helper.getDefaultDateFormat(),
					reference : 'workStartDateFrom',
					name : 'workStartDateFrom'
				}, {
					xtype : 'datefield',
					bind : {
						disabled : '{cbWorkStartDate.checked}'
					},
					width : 100,
					fieldLabel : 'To',
					labelAlign : 'top',
					labelSeparator : '',
					disabled : true,
					format : Helper.getDefaultDateFormat(),
					padding : '0 0 0 10',
					reference : 'workStartDateTo',
					name : 'workStartDateTo'
				}]
			}, {
				xtype : 'fieldcontainer',
				fieldLabel : 'Check Date',
				labelWidth : 120,
				labelSeparator : '',
				layout : 'hbox',
				items : [{
					xtype : 'checkbox',
					width : 20,
					inputValue : 1,
					uncheckedValue : 0,
					checked : true,
					name : 'isAllCheckDates',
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
					padding : '0 0 0 5',
					reference : 'checkDateFrom',
					name : 'checkDateFrom'
				}, {
					xtype : 'datefield',
					bind : {
						disabled : '{cbCheckDate.checked}'
					},
					width : 100,
					disabled : true,
					format : Helper.getDefaultDateFormat(),
					padding : '0 0 0 10',
					reference : 'checkDateTo',
					name : 'checkDateTo'
				}]
			}, {
				xtype : 'fieldcontainer',
				fieldLabel : 'Taxable',
				labelWidth : 120,
				cls : 'fieldContainerCls',
				layout : 'hbox',
				labelSeparator : '',
				items : [{
					xtype : 'checkbox',
					width : 20,
					inputValue : 1,
					uncheckedValue : 0,
					checked : false,
					name : 'isTaxable',
					labelAlign : 'top',
					reference : 'isTaxable'

				}, {
					xtype : 'fieldcontainer',
					fieldLabel : 'Worked Hours',
					labelWidth : 120,
					cls : 'fieldContainerCls',
					layout : 'hbox',
					labelSeparator : '',
					items : [{
						xtype: 'checkbox',
						width: 20,
						inputValue: 1,
						uncheckedValue: 0,
						checked: false,
						name: 'isWorkedHours',
						labelAlign: 'top',
						reference: 'isWorkedHours'
					}]
				}]
			}]
		}]
	}, {
		xtype : 'customgrid',
		region : 'center',
		viewConfig : {
			// based upon adjustment change the row color of grid row
			getRowClass : function(record, rowIndex, rowParams, store) {
			 if(record.get('batchType') != null && record.get('batchType') == "PensionOnly"){  
                	return 'bw-grid-worklist-purple-cp';
				}
				if (record.get('isAdjustment') === 1) {
					if (record.get('isCheckNumbersAssigned') === 1) {
						return 'bw-grid-adjustment-cp';
					} else {
						return 'bw-grid-adjustment';
					}
				} else {
					if (record.get('isCheckNumbersAssigned') === 1) {
						return 'bw-grid-cp';
					} else {
						return 'bw-grid-open';
					}
				}
			}
		},
		enablePaging : {
			storeName : '{employeeList}'
		},
		modelName : 'CapsPay.model.inquiry.Employee',
		reference : 'employeeGrid',
		/*
		 * enablePaging : { storeName : '{employeeList}' },
		 */
		tbar : [{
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
		}],
		dockedItems : [{
			xtype : 'toolbar',
			dock : 'bottom',
			layout : 'hbox',
			style : 'background-color:white;',
			padding : '5 0 0 0',
			defaults : {
				labelSeparator : ''
			},
			items : [{
				xtype : 'displayfield',
				fieldLabel : 'Total Units',
				renderer : Ext.util.Format.numberRenderer('0.00'),
				reference : 'totalUnits'
			}, {
				xtype : 'displayfield',
				margin : '0 20 0 25',
				labelWidth : 150,
				fieldLabel : 'Total Pension Units',
				renderer : Ext.util.Format.numberRenderer('0.00'),
				reference : 'totalPensionUnits'
			}, {
				xtype : 'displayfield',
				margin : '0 20 0 25',
				fieldLabel : 'Total Amount',
				renderer : Ext.util.Format.numberRenderer('0,000.00'),
				reference : 'totalAmount'
			}, {
				xtype : 'displayfield',
				margin : '0 20 0 25',
				fieldLabel : 'Total Paid',
				renderer : Ext.util.Format.numberRenderer('0,000.00'),
				reference : 'totalPaid'
			}]
		}],
		columns : [{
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
			minWidth : 40
		}, {
			text : 'Work Start Date',
			dataIndex : 'workStartDate',
			minWidth : 120
		}, {
			text : 'Work End Date',
			dataIndex : 'workEndDate',
			minWidth : 120
		}, {
			text : 'Location',
			dataIndex : 'locationCode',
			minWidth : 80
		}, {
			text : 'Client Name',
			dataIndex : 'clientName',
			flex : 1,
			minWidth : 200
		}, {
			text : 'Occ Code',
			dataIndex : 'occupationCode',
			minWidth : 100
		}, {
			text : 'Taxable',
			dataIndex : 'isTaxable',
			minWidth : 100,
			renderer : function(value) {
				if (value == 1) {
					value = 'Y';
				}else{
					value = 'N';
				}
				return value;
			}
		}, {
			text : 'Worked Hours',
			dataIndex : 'isWorkedHours',
			minWidth : 100,
			renderer : function(value) {
				if (value == 1) {
					value = 'Y';
				}else{
					value = 'N';
				}
				return value;
			}
		}, {
			text : 'Pay Code',
			dataIndex : 'payCode',
			minWidth : 80
		}, {
			text : 'Pay Code Description',
			dataIndex : 'payTypeDescription',
			minWidth : 100
		}, {
			text : 'Pay Units',
			dataIndex : 'payUnits',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			minWidth : 100
		}, {
			text : 'Pay Amount',
			dataIndex : 'payAmount',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			minWidth : 100
		}, {
			text : 'Hourly Scale Rate',
			dataIndex : 'hourlyScaleRate',
			renderer : Ext.util.Format.numberRenderer('0.000000'),
			minWidth : 120
		}, {
			text : 'Pay Rate',
			dataIndex : 'payRate',
			renderer : Ext.util.Format.numberRenderer('0.000000'),
			minWidth : 100
		}, {
			text : 'Union',
			dataIndex : 'unionId',
			minWidth : 70
		}, {
			text : 'Contract Type',
			dataIndex : 'contractType',
			minWidth : 80
		}, {
			text : 'Agent',
			dataIndex : 'agentNumber',
			minWidth : 50
		}, {
			text : 'Invoice Number',
			dataIndex : 'invoiceNumber',
			minWidth : 80,
			renderer : function(value) {
				if (value == 0) {
					value = '';
				}
				return value;
			}
		}, {
			text : 'Check Number',
			dataIndex : 'checkNumber',
			minWidth : 80,
			renderer : function(value) {
				if (value == 0) {
					value = '';
				}
				return value;
			}
		}, {
			text : 'Check Date',
			dataIndex : 'checkDate',
			minWidth : 80,
			renderer : function(value) {
				if (value == '1970-01-01') {
					value = '';
				}
				return value;
			}
		}, {
			text : 'Rev Mask',
			dataIndex : 'revMaskCorp',
			minWidth : 100
		}, {
			text : 'Exp Mask',
			dataIndex : 'expMaskCorp',
			minWidth : 60
		}, {
			text : 'Customer Number',
			dataIndex : 'customerNumber',
			minWidth : 150
		}, {
			text : 'Voucher',
			dataIndex : 'voucherNumber',
			minWidth : 100
		}, {
			text : 'Pension Hours',
			dataIndex : 'pensionHours',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			minWidth : 90
		}, {
			text : 'Pension Amount',
			dataIndex : 'pensionAmount',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			minWidth : 100
		}, {
			text : 'Payment Status',
			dataIndex : 'paymentStatus',
			minWidth : 100
		}],
		bind : {
			store : '{employeeList}'
		},
		listeners : {
			itemdblclick : 'onRowDoubleClick'
		},
		flex : 1,
		split : true
	}],
	listeners : {
		afterrender : 'onEmployeeRender'
	}
});
