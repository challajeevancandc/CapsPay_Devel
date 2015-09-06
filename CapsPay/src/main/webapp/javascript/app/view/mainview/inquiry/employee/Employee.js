/**
 * Main's inquiry - Employee view
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.mainview.inquiry.employee.Employee', {
	extend : 'Ext.container.Container',
	xtype : 'inquiry-employee',
	title : 'Employee',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.mainview.inquiry.employee.EmployeeModel',
			'CapsPay.view.mainview.inquiry.employee.EmployeeController',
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
	items : [ 
	       {
	    	   region : 'north',
	    	   xtype : 'form',
	    	   reference : 'employeeForm',
	    	   layout : 'column',
	    	  fieldDefaults :{
	    		  labelSeparator : ''
	    	  },
	    	   items : [
	    	            //////////////////////////////First column starts here //////////////////////////////////////////  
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
					items : [ {
						columnWidth : .50,
						xtype : 'combo',
						selectOnFocus : true,
						valueField : 'empSearch',
						displayField : 'empSearchParam',
						reference : 'empSearchCmb',
						value : 'SSN',
						queryMode : 'local',
						forceSelection : true,
						bind : {
							store : '{empSearchComboList}'
						},
						name : '',
						listeners : {
							select : 'onEmpSearchComboSelect'
						}
					}, {
						columnWidth : .20,
						//width : 100,
						xtype : 'textfield',
						margin : '0 0 0 10',
						reference : 'txtSSN',
//						vtype : 'ssn',
//						plugins: [new Ux.InputTextMask('(99) 9999-9999')]
						//value:'___-__-____',
						width : '100%',
						maxWidth : 100,
						name : '',
						plugins: [new CapsPay.util.InputTextMask('999-99-9999')]
					},{
						columnWidth : .20,
						xtype : 'textfield',
						margin : '0 0 0 10',
						reference : 'txtEmployee',
						hidden : true,
						width : '100%',
						maxWidth : 100,
						name : ''
					},{
						columnWidth : .20,
						xtype : 'textfield',
						margin : '0 0 0 10',
						reference : 'txtEmployee1',
						hidden : true,
						width : '100%',
						maxWidth : 100,
						name : ''
					} ]
				},
				{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					margin : '-5 0 0 0',
				    style : 'visibility:hidden;'
				},
				{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Client',
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					width : '100%',
					maxWidth : 450,
					name : 'clientId'
				},{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Project #',
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					width : '100%',
					maxWidth : 450,
					name : 'projectNumber'
				},{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Union #',
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					width : '100%',
					maxWidth : 300,
					name : 'unionId'
				},{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Perf Type',
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					width : '100%',
					maxWidth : 300,
					name : 'perfType'
				},{
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					fieldLabel : 'Pay Type',
					width : '100%',
					maxWidth : 300,
					name : 'payType'
				},
				{
					xtype : 'radiogroup',
					//anchor : '35%',
					fieldLabel : 'Payment Status',
					// Arrange radio buttons into 3 columns, distributed
					// vertically
					//columns : 3,
					//vertical : true,
					layout : 'hbox',
					items : [ {
						boxLabel : 'Both',
						name : 'paymentStatus',
						inputValue : 'Both',
						checked : true
					}, {
						boxLabel : 'Paid',
						name : 'paymentStatus',
						margin : '0 0 0 10',
						inputValue : 'Paid'
					}, {
						boxLabel : 'Unpaid',
						name : 'paymentStatus',
						margin : '0 0 0 10',
						inputValue : 'Unpaid'
					} ]
				}]
	    		  
	    	   },
	    	   
	    	   //////////////////////////////Second column starts here //////////////////////////////////////////
	    	   {
	    		   columnWidth : 0.60,
	    		   xtype : 'container',
	    		   margin : '5 0 0 10',
	    		   //maxWidth : 500,
	    		   layout : {
	    			   type : 'vbox',
	    			   align : 'stretch',
	    			   pack : 'start'
	    		   },
	    		   items : [
	    		            {
	    		            	xtype : 'container',
	    		            	layout : 'column',
	    		            	items : [{
	    		            		columnWidth :1.0,
	    		            		maxWidth : 300,
	    		            		xtype : 'fieldcontainer',
	    							//margin:'0 0 0 20',
	    							layout : 'vbox',
	    							defaults : {
	    								// labelWidth : 100,
	    								xtype : 'combo'
	    							},
	    							items : [ {
	    								xtype : 'displayfield',
	    								fieldLabel : 'Current Employee',
	    								labelWidth : 120,
	    								name : 'currentEmployee'
	    							// labelStyle : 'visibility:hidden;'
	    							}, {
	    								xtype : 'displayfield',
	    								fieldLabel : 'Current Corporation',
	    								labelWidth : 120,
	    								margin : '-5 0 0 0',
	    								name : 'currentCorporation'
	    							// labelStyle : 'visibility:hidden;'
	    							} ]
	    		            	},{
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
	    		            },
	    		            
	    		            { 	xtype : 'combo',
	    		            	fieldLabel : 'Batch #',
	    		            	width : '100%',
	    						//anchor : '35%',
	    						//margin : '0 0 0 10',
	    						maxWidth : 400,
	    						labelWidth : 120,
	    						name : 'batchNumber'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Voucher #',
					//anchor : '30%',
					//margin : '0 0 0 10',
					maxWidth : 250,
					labelWidth : 120,
					name : 'voucherNumber'
				},
				{
					xtype : 'fieldcontainer',
					layout : 'hbox',
					items : [{
						xtype : 'customtextfield',
						fieldLabel : 'Check #',
						maxWidth : 250,
						labelWidth : 120,
						name : 'checkNumber'
					},{
						xtype : 'combo',
					fieldLabel : 'Consolidated By',
					//anchor : '30%',
					margin : '0 0 0 10',
					maxWidth : 200,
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
					}]
				},
				{
					xtype : 'fieldcontainer',
					fieldLabel : 'Work Start Date',
					labelWidth : 120,
					cls : 'fieldContainerCls',
					layout : 'hbox',
					labelSeparator : '',
					items : [ {
						xtype : 'checkbox',
						width : 20,
						inputValue : 1,
						uncheckedValue : 0,
						checked : true,
						name : 'isWorkStartDate',
						fieldLabel : 'All',
						//cls : 'tbLblCls',
						labelSeparator : '',
						labelAlign : 'top',
						reference : 'cbWorkStartDate',
						listeners : {
							change : 'onWorkStartDateChange'
						}
					}, {
						xtype : 'datefield',
						bind:{
							disabled:'{cbWorkStartDate.checked}'
						},
						disabled: true,
						maxWidth : 100,
						padding : '0 0 0 5',
						fieldLabel : 'From',
						//cls : 'tbLblCls',
						labelSeparator : '',
						labelAlign : 'top',
						format : Helper.getDefaultDateFormat(),
						//value : new Date(),
						reference : 'fromWorkStartDate',
						name : 'fromWorkStartDate'
					}, {
						xtype : 'datefield',
						bind:{
							disabled:'{cbWorkStartDate.checked}'
						},
						maxWidth : 100,
						fieldLabel : 'To',
						labelAlign : 'top',
						//cls : 'tbLblCls',
						labelSeparator : '',
						disabled: true,
						format : Helper.getDefaultDateFormat(),
						//value : new Date(),
						padding : '0 0 0 10',
						reference : 'toWorkStartDate',
						name : 'toWorkStartDate'
					} ]
				},
				{
					xtype : 'fieldcontainer',
					fieldLabel : 'Check Date',
					//cls : 'tbLblCls',
					labelWidth : 120,
					labelSeparator : '',
					layout : 'hbox',
					items : [ {
						xtype : 'checkbox',
						width : 20,
						inputValue : 1,
						uncheckedValue : 0,
						checked : true,
						name : 'isCheckDate',
						labelAlign : 'top',
						reference : 'cbCheckDate',
						listeners : {
							change : 'onCheckDateChange'
						}
					}, {
						xtype : 'datefield',
						bind:{
							disabled:'{cbCheckDate.checked}'
						},
						maxWidth : 100,
						disabled: true,
						format : Helper.getDefaultDateFormat(),
						//value : new Date(),
						padding : '0 0 0 5',
						reference : 'fromCheckDate',
						name : 'fromCheckDate'
					}, {
						xtype : 'datefield',
						bind:{
							disabled:'{cbCheckDate.checked}'
						},
						maxWidth : 100,
						disabled: true,
						format : Helper.getDefaultDateFormat(),
						//value : new Date(),
						padding : '0 0 0 10',
						reference : 'toCheckDate',
						name : 'toCheckDate'
					} ]
				}]
	    		  
	    	   }
	    	   ]
	       },  
	{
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
		}],

		dockedItems : [ {
			xtype : 'toolbar',
			dock : 'bottom',
			layout : 'hbox',
			style : 'background-color:white;',
			padding : '5 0 0 0',
			defaults:{
				labelSeparator : ''
			},
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Total Units'
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 20',
				labelWidth : 150,
				fieldLabel : 'Total Pension Units'
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 20',
				fieldLabel : 'Total Amount'
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 20',
				fieldLabel : 'Total Paid'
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
			hidden : true ,
			// flex : 1,
			minWidth : 120,
		}, {
			text : 'Pay Rate',
			dataIndex : 'payRate',
			hidden : true ,
			minWidth : 100,
		}, {
			text : 'Union',
			dataIndex : 'unionId',
			hidden : true ,
			minWidth : 70,
		}, {
			text : 'Contract Type',
			dataIndex : 'amContractType',
			hidden : true ,
			minWidth : 80,
		}, {
			text : 'Agent',
			dataIndex : 'agentNum',
			hidden : true ,
			hidden : true,
			minWidth : 50,
		}, {
			text : 'Invoice Number',
			dataIndex : 'invoiceNum',
			hidden : true ,
			minWidth : 80,
		}, {
			text : 'Check Number',
			dataIndex : 'checkNumber',
			hidden : true ,
			hidden : true,
			minWidth : 80,
		}, {
			text : 'Pay Date',
			dataIndex : 'payDate',
			hidden : true ,
			minWidth : 80,
		}, {
			text : 'Exp Mask',
			dataIndex : 'expMaskCorp',
			hidden : true ,
			minWidth : 60,
		}, {
			text : 'Rev Mask',
			dataIndex : 'revMaskCorp',
			hidden : true ,
			minWidth : 100,
		}, {
			text : 'Customer Number',
			dataIndex : 'amCustomerNum',
			hidden : true ,
			minWidth : 150,
		}, {
			text : 'Voucher',
			dataIndex : 'voucherNumber',
			hidden : true ,
			minWidth : 100,
		}, {
			text : 'Pension Hours',
			dataIndex : 'pensionHours',
			hidden : true ,
			minWidth : 90,
		}, {
			text : 'Payment Status',
			dataIndex : 'paymentStatus',
			hidden : true ,
			minWidth : 100,
		}, {
			text : 'SSN',
			dataIndex : 'ssn',
			hidden : true,
			minWidth : 40,
		}, {
			text : 'Name',
			dataIndex : 'empName',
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
			hidden : true ,
			minWidth : 100,
		} ],
		bind : {
			store : '{employeeList}'
		},
		flex : 1,
		split : true
	} ]
});

