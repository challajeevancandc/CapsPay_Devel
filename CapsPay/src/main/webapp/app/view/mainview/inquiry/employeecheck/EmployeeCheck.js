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
	items : [ 
	          
		       {
		    	   region : 'north',
		    	   xtype : 'form',
		    	   reference : 'empCheckForm',
		    	   modelName :'CapsPay.model.inquiry.EmployeeCheck',
		    	   layout : 'column',
		    	  bodyPadding : 5,
		    	   items : [
		    	            //////////////////////////////First column starts here //////////////////////////////////////////  
		    	            {
		    		   columnWidth : 0.40,
		    		   xtype : 'container',
		    		  // margin : '5 0 0 10',
		    		   maxWidth : 400,
		    		   layout : {
		    			   type : 'vbox',
		    			   align : 'stretch',
		    			   pack : 'start'
		    		   },
		    		   items : [{
		   				xtype : 'fieldcontainer',
				    	  fieldDefaults :{
				    		  labelSeparator : ''
				    	  },
						layout : {
							type : 'column',
							pack : 'start'
						},
						items : [ {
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
							//width : 100,
							xtype : 'textfield',
							margin : '0 0 0 10',
							reference : 'txtSSN',
							width : '100%',
							maxWidth : 100,
							name : 'ssn',
							plugins: [new CapsPay.util.InputTextMask('999-99-9999')],
							listeners : {
								specialkey : 'onEnterKeyPressed'
							}
						},{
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
						},{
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
						} ]
					},
					{
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						margin : '-5 0 0 0',
					    style : 'visibility:hidden;',
				    	  fieldDefaults :{
				    		  labelSeparator : ''
				    	  }
					},
					{
						xtype : 'hiddenfield',
						margin : '0 0 0 10',
						reference : 'txtEorEmployeeId',
						width : '100%',
						maxWidth : 100,
						name : 'eorEmployeeId'
					},
					{
		    			xtype:'customtextfield',
		    			fieldLabel:'Check #',
		    			width : '100%',
						maxWidth : 200,
						labelWidth : 80,
						labelSeparator : '',
						reference :'checkNum',
		    			name : 'checkNumber',
						listeners : {
							specialkey : 'onEnterClick'
						}
		    		},
		    		{
		    			xtype : 'tbspacer',
		    			height : 7
		    		},
		    		{
						xtype : 'radiogroup',
						width : '100%',
						fieldLabel : '',
						margin : '25 0 0 -3',
						layout : 'hbox',
						items : [ {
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
						} ],listeners : {
							change : 'onDataSelect'
						}
					}/*,
					{
						xtype : 'radiogroup',
						width : '100%',
						fieldLabel : '',
						layout : 'hbox',
						items : [ {
							boxLabel : 'Display W-2 Adj',
							name : 'displayw2',
							inputValue : 'displayw2Adj',
							checked : true
						}, {
							boxLabel : 'Do not Display W-2 Adj',
							name : 'displayw2',
							margin : '0 0 0 10',
							inputValue : 'notdisplayw2Adj'
						} ]
					}*/]
		    		  
		    	   },
		    	   
		    	   //////////////////////////////Second column starts here //////////////////////////////////////////
		    	   {
		    		   columnWidth : 0.60,
		    		   xtype : 'container',
		    		   margin : '0 0 0 10',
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
		    		            		maxWidth : 320,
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
		    								reference : 'dspCurrentEmployee',
		    								name : 'currentEmployee'
		    							// labelStyle : 'visibility:hidden;'
		    							}, {
		    								xtype : 'displayfield',
		    								fieldLabel : 'Current Corporation',
		    								labelWidth : 120,
		    								margin : '-5 0 0 0',
		    								reference : 'dspCurrentCorporation',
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

					{
						xtype : 'fieldcontainer',
						fieldLabel : 'Check Date',
						//cls : 'tbLblCls',
						cls : 'fieldContainerCls',
						labelWidth : 120,
						fieldDefaults :{
				    		  labelSeparator : ''
				    	  },
						layout : 'hbox',
						items : [ {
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
							bind:{
								disabled:'{cbCheckDate.checked}'
							},
							maxWidth : 100,
							disabled: true,
							format : Helper.getDefaultDateFormat(),
							//value : new Date(),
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
							bind:{
								disabled:'{cbCheckDate.checked}'
							},
							maxWidth : 100,
							disabled: true,
							format : Helper.getDefaultDateFormat(),
							//value : new Date(),
							fieldLabel : 'To',
							labelAlign : 'top',
							padding : '0 0 0 10',
							reference : 'toCheckDate',
							name : 'checkDateTo',
							listeners : {
								specialkey : 'onEnterClick'
							}
						} ]
					},
					{
						xtype : 'radiogroup',
						defaultType : 'radiofield',
						cls : 'empCheckRadio',
						margin : '0 0 0 -3',
						//width:'60%',
						defaults : {
							maxWidth:40,
							labelSeparator : ''
						},
						layout : 'hbox',
						items : [{
							xtype : 'combo',
							selectOnFocus : true,
							labelWidth : 115,
							fieldLabel : 'Tax Year',
							/*width : '35%',*/
							maxWidth : 200,
							labelWidth : 120,
							valueField : 'yearId',
							displayField : 'yearValue',
							queryMode : 'local',
							name : 'taxYear',
							value : '2016',
							bind : {
								store : '{taxYearList}'
							},
							listeners : {
								select : 'onDataSelect'
							}
						},{
							boxLabel : 'YTD',
							name : 'taxCalPeriod',
							margin : '0 0 0 5',
							checked : true,
							inputValue : 5,
							maxWidth:50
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
						} ],
						listeners : {
							change : 'onDataSelect'
						}
					},{
						xtype : 'container',
						items :[{xtype : 'button',
						text : 'Check Stub',
						listeners : {
							click : 'onCheckStubBtnClick'
						}}]
						
					}
					]
		    		  
		    	   }
		    	   ],
		    	   bbar : [ {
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
		   		},{
					xtype : 'button',
					text : 'Clear Filter',
					cls : 'tbLblCls',
					margin : '0 0 0 10',
					iconCls : 'clearFilter-icon',
					iconAlign : 'left',
					scale : 'small',
					disabled : true,
					listeners : {
						click : 'onClearFilterBtnClick'
					}
				
			} ]
		   		}, 
	          
	       ///////kamal//////   
	          
	         /* {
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
					// width : 100,
					xtype : 'textfield',
					margin : '0 0 0 10',
					reference : 'txtSSN',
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
					reference : 'txtEmployee',
					hidden : true,
					width : '100%',
					maxWidth : 100,
					name : ''
				}, {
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
		},
		{
    		xtype:'fieldcontainer',
    		layout:'hbox',
//    		labelWidth:80,
    		defaults:{
    			labelSeparator:'',
//    			labelAlign:'top'
    		},
    		items:[{
    			xtype:'customtextfield',
    			fieldLabel:'Check #',
    			anchor : '35%',
				maxWidth : 300,
    			name : 'check'
    		},
    		 {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelWidth : 100,
				labelStyle : 'visibility:hidden;'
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
        	}
    		]
    	},
		{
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
				xtype : 'combo',
				selectOnFocus : true,
				margin : '0 0 0 10',
				labelWidth : 80,
//				labelAlign : 'right',
				fieldLabel : 'Tax Year',
				width : '25%',
				maxWidth : 150,
				valueField : 'yearId',
				displayField : 'yearValue',
				bind : {
					store : '{taxYearList}'
				},
				name : '',
				value : '2015'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : '',
				anchor : '35%',
				maxWidth : 100,
				name : '',
				value : '2015'
			}, 
			{
				xtype : 'fieldcontainer',
				defaultType : 'radiofield',
				width:'60%',
				defaults : {
					//flex : 1,
					maxWidth:40,
					margin : '0 0 0 10'
				},
				layout : 'hbox',
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					margin : '0 0 0 10',
					labelWidth : 80,
//					labelAlign : 'right',
					fieldLabel : 'Tax Year',
					width : '25%',
					maxWidth : 150,
					valueField : 'yearId',
					displayField : 'yearValue',
					bind : {
						store : '{taxYearList}'
					},
					name : '',
					value : '2015'
				} ,{
					boxLabel : 'YTD',
					name : 'taxCalPeriod',
					checked : true,
					inputValue : 1,
					maxWidth:50,
//					id : 'ytdCalc'
				}, {
					xtype : 'displayfield',
					width : null,
					labelWidth : 25,
					fieldLabel : 'QTR'
				}, {
					boxLabel : '1st',
					name : 'taxCalPeriod',
					inputValue : 2,
//					id : '1stQtr'
				}, {
					boxLabel : '2nd',
					name : 'taxCalPeriod',
					inputValue : 3,
					margin : '0 0 0 10',
//					id : '2ndQtr'
				}, {
					boxLabel : '3rd',
					name : 'taxCalPeriod',
					inputValue : 4,
//					id : '3rdQtr'
				}, {
					boxLabel : '4th',
					name : 'taxCalPeriod',
					inputValue : 5,
//					id : '4thQtr'
				} ]
			}
			]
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
			} ]
		} ]
	},*/
	
	/*List  Grid starts here*/
	{
		xtype : 'customgrid',
		region : 'center',
		reference : 'employeeCheckGrid',
		enablePaging : {
			storeName : '{employeeCheckList}'
		},
		
		dockedItems : [ {
			xtype : 'toolbar',
			dock : 'bottom',
			//layout : 'hbox',
			style : 'background-color:white;',
			//padding : '5 0 0 0',
			// anchor : '80%',
			layout:{
				pack:'left'
			},
			items : [ {
				xtype : 'displayfield',
				reference : 'paidAmmount',
				fieldLabel : 'Paid Amount'
				} ]
		} ],
		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'EorEmployeeId',
			dataIndex : 'eorEmployeeId',
			minWidth : 80,
			// flex : 1,
			hidden : true
		}, {
			text : 'ProjectId',
			dataIndex : 'projectId',
			minWidth : 60,
			// flex : 1,
			hidden : true
		}, {
			text : 'ClientId',
			dataIndex : 'clientId',
			minWidth : 60,
			// flex : 1,
			hidden : true
		}, {
			text : 'Check #',
			dataIndex : 'checkNumber',
			minWidth : 60
		// flex : 1,
		}, {
			text : 'Bank #',
			dataIndex : 'bankNumber',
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
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			minWidth : 110
		}, {
			text : 'EFT Amount',
			dataIndex : 'eftAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			minWidth : 90
		}, {
			text : 'Paid',
			dataIndex : 'paid',
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			minWidth : 30
		}, {
			text : 'Cleared Date',
			dataIndex : 'postDate',
			// flex : 1,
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
			text : 'Tax State',
			dataIndex : 'taxState',
			// flex : 1,
			minWidth : 100,
			hidden : true
		}, {
			text : 'Taxable Amount',
			dataIndex : 'taxAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			minWidth : 120
		}, {
			text : 'Nontax Amount',
			dataIndex : 'nontaxAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			minWidth : 120
		}, {
			text : 'Check Type',
			dataIndex : 'checkType',
			// flex : 1,
			minWidth : 60
		}, {
			text : 'Batch #',
			dataIndex : 'batchId',
			// flex : 1,
			minWidth : 60
		}, {
			text : 'Invoice #',
			dataIndex : 'invoiceNumber',
			// flex : 1,
			minWidth : 100
		}, {
			text : 'Payment Type',
			dataIndex : 'paymentType',
			// flex : 1,
			minWidth : 120,
			hidden : true
		} ],
		bind : {
			store : '{employeeCheckList}'
		},
		listeners : {
			itemdblclick : 'openFormrDetails'
		},
		flex : 1,
		split : true
	} ]
});
