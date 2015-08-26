/**
 * Main's inquiry - EmployeeWorkedByState view
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.mainview.inquiry.employeeworkedbystate.EmployeeWorkedByState', {
	extend : 'Ext.container.Container',
	xtype : 'inquiry-employeeworkedbystate',
	title : 'EmployeeWorkedByState',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.mainview.inquiry.employeeworkedbystate.EmployeeWorkedByStateModel',
			'CapsPay.view.mainview.inquiry.employeeworkedbystate.EmployeeWorkedByStateController',
			'CapsPay.view.common.CustomForm' ],
	controller : 'inquiry-employeeworkedbystate-viewctrl',
	viewModel : {
		type : 'inquiry-employeeworkedbystate-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'employeeWorkedByStateGrid',
	formReference : 'employeeWorkedByStateForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'north',
		maxHeight : 230,
		height : '40%',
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
					selectOnFocus : true,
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
					//width : 100,
					xtype : 'textfield',
					margin : '0 0 0 10',
					reference : 'txtSSN',
//					vtype : 'ssn',
//					plugins: [new Ux.InputTextMask('(99) 9999-9999')]
					//value:'___-__-____',
					width : '100%',
					maxWidth : 100,
					name : '',
					plugins: [new CapsPay.util.InputTextMask('999-99-9999')]
				},{
					columnWidth : .01,
					xtype : 'textfield',
					margin : '0 0 0 10',
					reference : 'txtEmployee',
					hidden : true,
					width : '100%',
					maxWidth : 100,
					name : ''
				},{
					columnWidth : .01,
					xtype : 'textfield',
					margin : '0 0 0 10',
					reference : 'txtEmployee1',
					hidden : true,
					width : '100%',
					maxWidth : 100,
					name : ''
				}, ]
			}, {
				xtype : 'fieldcontainer',
				margin:'0 0 0 20',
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
				selectOnFocus : true,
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
				labelWidth : 210,
				labelStyle : 'visibility:hidden;'
			},{
				xtype : 'tbspacer',
				width : 110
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
				selectOnFocus : true,
				fieldLabel : 'Office',
				anchor : '35%',
				maxWidth : 400,
				name : ''
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 118,
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'tbspacer',
				width : 25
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
				selectOnFocus : true,
				fieldLabel : 'State',
				anchor : '25%',
				maxWidth : 150,
				name : ''
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 180,
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'tbspacer',
				width : 88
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
				fieldLabel : '',
				// Arrange radio buttons into two columns, distributed
				// vertically
				columns : 2,
				vertical : true,
				items : [ {
					boxLabel : 'Show Daily Totals',
					name : 'showTotals',
					inputValue : 'shoeDailyTotal',
					checked : true
				}, {
					boxLabel : 'Show Weekly Total',
					name : 'showTotals',
					inputValue : 'showWeeklyTotal'
				}]
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 100,
				labelStyle : 'visibility:hidden;'
			},{
				xtype : 'tbspacer',
				width : 88
			}, {
				xtype : 'radiogroup',
				anchor : '35%',
				fieldLabel : 'End of Week',
				labelWidth:80,
				// Arrange radio buttons into two columns, distributed
				// vertically
				columns : 2,
				vertical : true,
				items : [ {
					boxLabel : 'Sunday',
					name : 'endOfWeek',
					inputValue : 'sunday',
					checked : true
				}, {
					boxLabel : 'Saturday',
					name : 'endOfWeek',
					inputValue : 'saturday'
				}]
			},  {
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
		reference : 'employeeWorkedByStateGrid',
		enablePaging : {
			storeName : '{employeeWorkedByStateList}',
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
				fieldLabel : 'Total Days'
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
				fieldLabel : 'Gross'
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
				fieldLabel : 'Taxable'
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
				fieldLabel : 'Non-Taxable'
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
			text : 'IdEorEmployee',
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
			text : 'First Work Date',
			dataIndex : 'workStartDate',
			minWidth : 130
		}, {
			text : 'Last Work Date',
			dataIndex : 'workEndDate',
			// flex : 1,
			minWidth : 130
		}, {
			text : 'State',
			dataIndex : 'workState',
			// flex : 1,
			minWidth : 50
		}, {
			text : 'Units',
			dataIndex : 'payUnits',
			// flex : 1,
			minWidth : 40,
		}, {
			text : 'Gross Dollars',
			dataIndex : 'grossAmount',
			// flex : 1,
			minWidth : 100,
		}, {
			text : 'Work Days',
			dataIndex : 'workDays',
			// flex : 1,
			minWidth : 90,
		}, {
			text : 'Taxable Gross',
			dataIndex : 'taxableGross',
			// flex : 1,
			minWidth : 120,
		}, {
			text : 'Non-Taxable Gross',
			dataIndex : 'nonTaxableGross',
			// flex : 1,
			minWidth : 140,
		}],
		bind : {
			store : '{employeeWorkedByStateList}'
		},
		flex : 1,
		split : true
	} ]
});

