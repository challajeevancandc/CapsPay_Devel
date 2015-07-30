/**
 * Main's inquiry - Employee view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.inquiry.employee.Employee', {
	extend : 'Ext.container.Container',
	xtype : 'inquiry-employee',
	title : 'Employee',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.inquiry.employee.EmployeeModel',
			'CapsPay.view.inquiry.employee.EmployeeController',
			'CapsPay.view.common.CustomForm' ],
	controller : 'inquiry-employee-viewctrl',
	viewModel : {
		type : 'inquiry-employee-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'employeeGrid',
	formReference : 'employeeForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'north',
		maxHeight : 270,
		height : '55%',
		layout : 'vbox',
		defaults : {
			// labelWidth : 100,
			width : '100%'
		},
		bodyPadding : 10,
		flex : 1,
		items : [ {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			defaults : {
				// labelWidth : 100,
				xtype : 'combo'
			},
			items : [ {
				xtype : 'fieldcontainer',
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [ {
					columnWidth : .02,
					xtype : 'combo',
					valueField : 'empSearch',
					displayField : 'empSearchParam',
					reference : 'empSearchCmb',
					value : 'SSN',
					queryMode : 'local',
					forceSelection : true,
					listConfig : {
						minWidth : 300
					},
					bind : {
						store : '{empSearchComboList}'
					},
					name : '',
					listeners : {
						select : 'onEmpSearchComboSelect'
					}
				}, {
					columnWidth : .01,
					xtype : 'textfield',
					margin : '0 0 0 10',
					reference : 'ssnTxt',
					vtype:'ssn',
					mask: '___-___-___',
					maxLength:9,
					minLength:9,
					width : '25%',
					maxWidth : 200,
					name : ''
				}, {
					columnWidth : .01,
					xtype : 'textfield',
					margin : '0 0 0 10',
					reference : 'employeeNumTxt',
					hidden : true,
					width : '25%',
					maxWidth : 150,
					name : ''
				}, {
					columnWidth : .02,
					xtype : 'fieldcontainer',
					reference : 'ssn4last_name',
					hidden : true,
					layout : {
						type : 'column',
						pack : 'start'
					},
					items : [ {
						columnWidth : .01,
						xtype : 'textfield',
						value : '___-___-___',
						maxLength:9,
						minLength:9,
						margin : '0 0 0 10',
						width : '25%',
						maxWidth : 200,
						name : ''
					}, {
						columnWidth : .01,
						xtype : 'textfield',
						width : '25%',
						maxWidth : 150,
						name : ''
					} ]
				}, {
					columnWidth : .02,
					xtype : 'fieldcontainer',
					reference : 'last_first_name',
					hidden : true,
					layout : {
						type : 'column',
						pack : 'start'
					},
					items : [ {
						columnWidth : .01,
						xtype : 'textfield',
						margin : '0 0 0 10',
						width : '25%',
						maxWidth : 200,
						name : ''
					}, {
						columnWidth : .01,
						xtype : 'textfield',
						width : '25%',
						maxWidth : 150,
						name : ''
					} ]
				}, {
					columnWidth : .01,
					xtype : 'textfield',
					margin : '0 0 0 10',
					reference : 'phoneTxt',
					hidden : true,
					width : '25%',
					maxWidth : 150,
					name : ''
				}, {
					columnWidth : .01,
					xtype : 'textfield',
					margin : '0 0 0 10',
					reference : 'corpnameTxt',
					hidden : true,
					width : '25%',
					maxWidth : 150,
					name : ''
				}, {
					columnWidth : .01,
					xtype : 'textfield',
					margin : '0 0 0 10',
					reference : 'corpfedidTxt',
					hidden : true,
					width : '25%',
					maxWidth : 150,
					name : ''
				},

				]
			}, {
				xtype : 'fieldcontainer',
				layout : 'vbox',
				defaults : {
					// labelWidth : 100,
					xtype : 'combo'
				},
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Current Employee',
					labelWidth : 130,
					name : ''
				// labelStyle : 'visibility:hidden;'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Current Corporation',
					labelWidth : 130,
					margin : '-10 0 0 0',
					name : ''
				// labelStyle : 'visibility:hidden;'
				} ]
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 100,
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'combo',
				fieldLabel : 'Drill Down to',
				labelWidth : 100,
				valueField : 'drillId',
				displayField : 'drillIdDescription',
				reference : 'drillIdCmb',
				value : '1',
				queryMode : 'local',
				forceSelection : true,
				listConfig : {
					minWidth : 300
				},
				bind : {
					store : '{drillIdComboList}'
				},
				name : ''
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 100,
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 100,
				labelStyle : 'visibility:hidden;'
			} ]
		}, {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			defaults : {
				// labelWidth : 100,
				xtype : 'combo'
			},
			items : [ {
				fieldLabel : 'Client',
				anchor : '35%',
				maxWidth : 400,
				name : ''
			}, {
				fieldLabel : 'Batch #',
				anchor : '35%',
				margin : '0 0 0 10',
				maxWidth : 400,
				name : ''
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 100,
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 100,
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 100,
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 100,
				labelStyle : 'visibility:hidden;'
			} ]
		}, {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			defaults : {
				// labelWidth : 100,
				xtype : 'combo'
			},
			items : [ {
				fieldLabel : 'Project #',
				anchor : '35%',
				maxWidth : 400,
				name : ''
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Voucher #',
				anchor : '30%',
				margin : '0 0 0 10',
				maxWidth : 250,
				name : ''
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 100,
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 100,
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 100,
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 100,
				labelStyle : 'visibility:hidden;'
			} ]
		}, {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			defaults : {
				// labelWidth : 100,
				xtype : 'combo'
			},
			items : [ {
				fieldLabel : 'Union #',
				anchor : '35%',
				maxWidth : 300,
				name : ''
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Check #',
				anchor : '30%',
				margin : '0 0 0 10',
				maxWidth : 250,
				name : ''
			}, {
				xtype : 'displayfield',
				fieldLabel : 'All',
				labelWidth : 100,
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'All',
				labelWidth : 100
			// labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'From',
				labelWidth : 100
			// labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'To',
				labelWidth : 130,
				margin : '0 0 0 20'
			// labelStyle : 'visibility:hidden;'
			} ]
		}, {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			defaults : {
			// labelWidth : 100,
			// xtype : 'customtextfield'
			},
			items : [ {
				xtype : 'combo',
				fieldLabel : 'Perf Type',
				anchor : '25%',
				maxWidth : 220,
				name : ''
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 210,
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'tbspacer',
				width : 90
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 10',
				labelWidth : 100,
				labelAlign : 'right',
				fieldLabel : 'Work Start Date'

			}, {
				xtype : 'checkbox',
				fieldLabel : '',
				checked : true,
				inputValue : 1,
				uncheckedValue : 0,
				name : '',
				reference : 'cbWorkStartDate'
			}, {
				xtype : 'datefield',
				fieldLabel : '',
				bind : {
					disabled : '{cbWorkStartDate.checked}'
				},
				anchor : '10%',
				maxWidth : 200,
				disabled : true,
				format : Helper.getDefaultDateFormat(),
				value : new Date(),
				name : ''
			}, {
				xtype : 'datefield',
				fieldLabel : '',
				bind : {
					disabled : '{cbWorkStartDate.checked}'
				},
				anchor : '10%',
				maxWidth : 200,
				disabled : true,
				format : Helper.getDefaultDateFormat(),
				value : new Date(),
				name : ''
			} ]
		}, {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			defaults : {
			// labelWidth : 100,
			// xtype : 'customtextfield'
			},
			items : [ {
				xtype : 'combo',
				fieldLabel : 'Perf Type',
				anchor : '25%',
				maxWidth : 220,
				name : ''
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 210,
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'tbspacer',
				width : 90
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 10',
				labelWidth : 100,
				labelAlign : 'right',
				fieldLabel : 'Check Date'

			}, {
				xtype : 'checkbox',
				fieldLabel : '',
				checked : true,
				inputValue : 1,
				uncheckedValue : 0,
				name : '',
				reference : 'cbCheckDate'
			}, {
				xtype : 'datefield',
				fieldLabel : '',
				bind : {
					disabled : '{cbCheckDate.checked}'
				},
				anchor : '10%',
				maxWidth : 200,
				disabled : true,
				format : Helper.getDefaultDateFormat(),
				value : new Date(),
				name : ''
			}, {
				xtype : 'datefield',
				fieldLabel : '',
				bind : {
					disabled : '{cbCheckDate.checked}'
				},
				anchor : '10%',
				maxWidth : 200,
				disabled : true,
				format : Helper.getDefaultDateFormat(),
				value : new Date(),
				name : ''
			} ]
		}, {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			defaults : {
				// labelWidth : 100,
				xtype : 'combo'
			},
			items : [ {
				xtype : 'radiogroup',
				anchor : '35%',
				fieldLabel : 'Payment Status',
				// Arrange radio buttons into two columns, distributed
				// vertically
				columns : 3,
				vertical : true,
				items : [ {
					boxLabel : 'Both',
					name : 'paymentStatus',
					inputValue : 'Both',
					checked : true
				}, {
					boxLabel : 'Paid',
					name : 'paymentStatus',
					inputValue : 'Paid'
				}, {
					boxLabel : 'Unpaid',
					name : 'paymentStatus',
					inputValue : 'Unpaid'
				} ]
			}, {
				xtype : 'tbspacer',
				width : 130
			}, {
				fieldLabel : 'Consolidate By',
				anchor : '30%',
				margin : '0 0 0 10',
				maxWidth : 200,
				valueField : 'consolidateBy',
				displayField : 'consolidateByDescription',
				reference : 'consolidateByCmb',
				value : 'N',
				queryMode : 'local',
				forceSelection : true,
				listConfig : {
					minWidth : 200
				},
				bind : {
					store : '{consolidateByComboList}'
				},
				name : 'consolidateBy'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 100,
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 100,
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 100,
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 100,
				labelStyle : 'visibility:hidden;'
			} ]
		} ]
	}, {
		xtype : 'customgrid',
		region : 'center',
		reference : 'employeeGrid',
		enablePaging : {
			storeName : '{employeeList}',
		},
		tbar : [ {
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
		}, '-' ],

		dockedItems : [ {
			xtype : 'toolbar',
			dock : 'bottom',
			layout : 'hbox',
			style : 'background-color:white;',
			padding : '5 0 0 0',
			// anchor : '80%',
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Total Units'
			}, {
				xtype : 'tbspacer',
				width : 5
			}, {
				xtype : 'displayfield',
				name : ''
			}, {
				xtype : 'tbspacer',
				width : 50
			}, {
				xtype : 'displayfield',
				labelWidth : 100,
				fieldLabel : 'Total Pension Units'
			}, {
				xtype : 'tbspacer',
				width : 5
			}, {
				xtype : 'displayfield',
				fieldLabel : '',
				name : ''
			}, {
				xtype : 'tbspacer',
				width : 50
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Total Amount'
			}, {
				xtype : 'tbspacer',
				width : 5
			}, {
				xtype : 'displayfield',
				fieldLabel : '',
				name : ''
			}, {
				xtype : 'tbspacer',
				width : 50
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Total Paid'
			}, {
				xtype : 'tbspacer',
				width : 5
			}, {
				xtype : 'displayfield',
				fieldLabel : '',
				name : ''
			} ]
		} ],
		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'Idpay Card Gross',
			dataIndex : 'id',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'Is Adjustment',
			dataIndex : 'isAdjustment',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'Check Numbers Assigned',
			dataIndex : 'isCheckNumbersAssigned',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'Project',
			dataIndex : 'projectName',
			flex : 1,
			minWidth : 200
		}, {
			text : 'Batch',
			dataIndex : 'idBatch',
			// flex : 1,
			minWidth : 40
		}, {
			text : 'Work Start Date',
			dataIndex : 'workStartDate',
			// flex : 1,
			minWidth : 120
		}, {
			text : 'Work End Date',
			dataIndex : 'workEndDate',
			// flex : 1,
			minWidth : 120
		}, {
			text : 'Location',
			dataIndex : 'locCode',
			// flex : 1,
			minWidth : 80,
		}, {
			text : 'Client Name',
			dataIndex : 'clientName',
			flex : 1,
			minWidth : 200,
		}, {
			text : 'Occ Code',
			dataIndex : 'occCode',
			// flex : 1,
			minWidth : 100,
		}, {
			text : 'Pay Code',
			dataIndex : 'amPayCode',
			// flex : 1,
			minWidth : 80,
		}, {
			text : 'Pay Units',
			dataIndex : 'payUnits',
			// flex : 1,
			minWidth : 100,
		}, {
			text : 'Pay Amount',
			dataIndex : 'payAmount',
			// flex : 1,
			minWidth : 100,
		}, {
			text : 'Hourly Scale Rate',
			dataIndex : 'hourlyScaleRate',
			// flex : 1,
			minWidth : 120,
		}, {
			text : 'Pay Rate',
			dataIndex : 'payRate',
			// flex : 1,
			minWidth : 100,
		}, {
			text : 'Union',
			dataIndex : 'unionId',
			// flex : 1,
			minWidth : 70,
		}, {
			text : 'Contract Type',
			dataIndex : 'amContractType',
			// flex : 1,
			minWidth : 80,
		}, {
			text : 'Agent',
			dataIndex : 'agentNum',
			// flex : 1,
			hidden : true,
			minWidth : 50,
		}, {
			text : 'Invoice Number',
			dataIndex : 'invoiceNum',
			// flex : 1,
			minWidth : 80,
		}, {
			text : 'Check Number',
			dataIndex : 'checkNumber',
			// flex : 1,
			hidden : true,
			minWidth : 80,
		}, {
			text : 'Pay Date',
			dataIndex : 'payDate',
			// flex : 1,
			minWidth : 80,
		}, {
			text : 'Exp Mask',
			dataIndex : 'expMaskCorp',
			// flex : 1,
			minWidth : 60,
		}, {
			text : 'Rev Mask',
			dataIndex : 'revMaskCorp',
			// flex : 1,
			minWidth : 60,
		}, {
			text : 'Customer Number',
			dataIndex : 'amCustomerNum',
			// flex : 1,
			minWidth : 100,
		}, {
			text : 'Voucher',
			dataIndex : 'voucherNumber',
			// flex : 1,
			minWidth : 80,
		}, {
			text : 'Pension Hours',
			dataIndex : 'pensionHours',
			// flex : 1,
			minWidth : 90,
		}, {
			text : 'Payment Status',
			dataIndex : 'paymentStatus',
			// flex : 1,
			minWidth : 100,
		}, {
			text : 'SSN',
			dataIndex : 'ssn',
			// flex : 1,
			hidden : true,
			minWidth : 40,
		}, {
			text : 'Name',
			dataIndex : 'empName',
			// flex : 1,
			hidden : true,
			minWidth : 60,
		}, {
			text : 'IdEorEmployee',
			dataIndex : 'idEorEmployee',
			// flex : 1,
			hidden : true,
			minWidth : 100,
		}, {
			text : 'Pay Frequency',
			dataIndex : 'payFrequency',
			// flex : 1,
			minWidth : 100,
		} ],
		bind : {
			store : '{employeeList}'
		},
		flex : 1,
		split : true
	} ]
});
//Ext.apply(Ext.form.VTypes, {
//    'ssn' : function() {
//        var re = /^\d{3}-\d{2}-\d{4}$/;
//        return function (v) { return re.test(v); };
//    }(), 'ssnText': 'The SSN format is wrong, e.g., 123-45-6789'
//});