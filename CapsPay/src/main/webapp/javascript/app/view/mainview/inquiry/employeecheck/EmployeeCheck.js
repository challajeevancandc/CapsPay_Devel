/**
 * Main's inquiry - EmployeeCheck view
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.mainview.inquiry.employeecheck.EmployeeCheck', {
	extend : 'Ext.container.Container',
	xtype : 'inquiry-employeecheck',
	title : 'EmployeeCheck',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.mainview.inquiry.employeecheck.EmployeeCheckModel',
			'CapsPay.view.mainview.inquiry.employeecheck.EmployeeCheckController',
			'CapsPay.view.common.CustomForm' ],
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
	items : [ {
		region : 'north',
		maxHeight : 210,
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
					// width : 100,
					xtype : 'textfield',
					margin : '0 0 0 10',
					reference : 'ssnTxt',
					// vtype : 'ssn',
					// plugins: [new Ux.InputTextMask('(99) 9999-9999')]
					// value:'___-__-____',
					width : '100%',
					maxWidth : 100,
					name : '',
					plugins : [ new CapsPay.util.InputTextMask('999-99-9999') ]
				}, {
					columnWidth : .01,
					xtype : 'textfield',
					margin : '0 0 0 10',
					reference : 'employeeTxt',
					hidden : true,
					width : '100%',
					maxWidth : 100,
					name : ''
				}, {
					columnWidth : .01,
					xtype : 'textfield',
					margin : '0 0 0 10',
					reference : 'employeeTxt1',
					hidden : true,
					width : '100%',
					maxWidth : 100,
					name : ''
				}, ]
			}, {
				xtype : 'fieldcontainer',
				margin : '0 0 0 20',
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
		},
		{
    		xtype:'fieldcontainer',
    		layout:'hbox',
    		fieldLabel:'Check Date',
    		cls : 'fieldContainerCls',
    		labelWidth:80,
    		defaults:{
    			labelSeparator:'',
    			labelAlign:'top'
    		},
    		items:[{
    			xtype:'checkbox',
    			fieldLabel:'All',
    			reference:'chkAll',
    			checked:true
    		},{
    			xtype:'datefield',
    			fieldLabel:'From',
    			value: new Date(),
    			format: Helper.getDefaultDateFormat(),
    			margin:'0 0 0 10',
    			maxWidth:100,
    			bind:{
    				disabled:'{chkAll.checked}'
    			}
    		},
    		{
    			xtype:'datefield',
    			fieldLabel:'To',
    			value: new Date(),
    			format: Helper.getDefaultDateFormat(),
    			margin:'0 0 0 10',
    			maxWidth:100,
    			bind:{
    				disabled:'{chkAll.checked}'
    			}
    		}]
    	},
		/*{
			xtype : 'fieldcontainer',
			layout : 'hbox',
			items : [ {
				xtype : 'customtextfield',
				fieldLabel : 'Check #',
				anchor : '35%',
				maxWidth : 300,
				name : ''
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 100,
				labelStyle : 'visibility:hidden;'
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
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 210,
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'tbspacer',
				width : 50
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
		},*/ {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			defaults : {
			// labelWidth : 100,
			// xtype : 'customtextfield'
			},
			items : [ {
				xtype : 'radiogroup',
				anchor : '35%',
				fieldLabel : '',
				// Arrange radio buttons into two columns, distributed
				// vertically
				// columns : 3,
				vertical : true,
				items : [ {
					boxLabel : 'All Checks',
					name : 'checks',
					inputValue : 'allChecks',
					checked : true
				}, {
					boxLabel : 'Active Checks',
					name : 'checks',
					inputValue : 'activeChecks'
				}, {
					boxLabel : 'Voided Checks',
					name : 'checks',
					inputValue : 'voidedChecks'
				} ]
			}, {
				xtype : 'tbspacer',
				width : 50
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 10',
				labelWidth : 100,
				labelAlign : 'right',
				fieldLabel : 'Tax Year'

			}, {
				xtype : 'combo',
				fieldLabel : '',
				anchor : '35%',
				maxWidth : 100,
				name : '',
				value : '2015'
			}, {
				xtype : 'radio',
				fieldLabel : '',
				checked : true,
				margin : '0 0 0 10',
				boxLabel : 'YTD',
				name : 'ytd',
				inputValue : 'YTD'
			}, {
				xtype : 'radiogroup',
				// anchor : '35%',
				fieldLabel : 'QTR',
				labelWidth : 30,
				margin : '0 0 0 20',
				// Arrange radio buttons into two columns, distributed
				// vertically
				// columns : 4,
				vertical : true,
				items : [ {
					boxLabel : '1st',
					name : 'qtr',
					inputValue : '1st'
				}, {
					boxLabel : '2nd',
					name : 'qtr',
					inputValue : '2nd'
				}, {
					boxLabel : '3rd',
					name : 'qtr',
					inputValue : '3rd'
				}, {
					boxLabel : '4th',
					name : 'qtr',
					inputValue : '4th'
				} ]
			}, ]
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
					boxLabel : 'Display W-2 Adj',
					name : 'displayw2',
					inputValue : 'displayw2Adj',
					checked : true
				}, {
					boxLabel : 'Do not Display W-2 Adj',
					name : 'displayw2',
					inputValue : 'notdisplayw2Adj'
				} ]
			}, {
				xtype : 'tbspacer',
				width : 130
			}, {
				xtype : 'button',
				text : 'Check Stub',
				// margin : '25 10 0 10',
				listeners : {
					click : 'onCheckStubBtnClick'
				}
			}, ]
		} ]
	}, {
		xtype : 'customgrid',
		region : 'center',
		reference : 'employeeGrid',
		enablePaging : {
			storeName : '{employeeCheckList}',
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
			//layout : 'hbox',
			style : 'background-color:white;',
			//padding : '5 0 0 0',
			// anchor : '80%',
			layout:{
				pack:'center'
			},
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Paid Amount'
				} ]
		} ],
		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'IdeorEmployee',
			dataIndex : 'id',
			minWidth : 80,
			// flex : 1,
			hidden : true
		}, {
			text : 'Idproject',
			dataIndex : 'idProject',
			minWidth : 60,
			// flex : 1,
			hidden : true
		}, {
			text : 'Idclient',
			dataIndex : 'idClient',
			minWidth : 60,
			// flex : 1,
			hidden : true
		}, {
			text : 'Check #',
			dataIndex : 'checkNum',
			minWidth : 60
		// flex : 1,
		}, {
			text : 'Bank #',
			dataIndex : 'bankNum',
			minWidth : 60
		// flex : 1,
		}, {
			text : 'Check Date',
			dataIndex : 'checkDate',
			// flex : 1,
			minWidth : 100
		}, {
			text : 'Start Date',
			dataIndex : 'startDate',
			// flex : 1,
			minWidth : 100
		}, {
			text : 'End Date',
			dataIndex : 'endDate',
			// flex : 1,
			minWidth : 90
		}, {
			text : 'Check Amount',
			dataIndex : 'checkAmount',
			// flex : 1,
			minWidth : 110
		}, {
			text : 'EFT Amount',
			dataIndex : 'eftAmount',
			// flex : 1,
			minWidth : 90
		}, {
			text : 'Paid',
			dataIndex : 'paid',
			// flex : 1,
			minWidth : 30
		}, {
			text : 'Paid Date',
			dataIndex : 'paidDate',
			// flex : 1,
			minWidth : 80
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
			text : 'Tax State',
			dataIndex : 'taxState',
			// flex : 1,
			minWidth : 100,
			hidden : true
		}, {
			text : 'Taxable Amount',
			dataIndex : 'taxableAmount',
			// flex : 1,
			minWidth : 120
		}, {
			text : 'Nontax Amount',
			dataIndex : 'nontaxAmount',
			// flex : 1,
			minWidth : 120
		}, {
			text : 'Check Type',
			dataIndex : 'checkType',
			// flex : 1,
			minWidth : 60
		}, {
			text : 'Batch #',
			dataIndex : 'idBatch',
			// flex : 1,
			minWidth : 60
		}, {
			text : 'Invoice #',
			dataIndex : 'invoiceNum',
			// flex : 1,
			minWidth : 100
		}, {
			text : 'Payment Type',
			dataIndex : 'paymentType',
			// flex : 1,
			minWidth : 120,
			hidden : true
		}, {
			text : 'Cleared Date',
			dataIndex : 'clearedDate',
			// flex : 1,
			minWidth : 100
		} ],
		bind : {
			store : '{employeeCheckList}'
		},
		flex : 1,
		split : true
	} ]
});
