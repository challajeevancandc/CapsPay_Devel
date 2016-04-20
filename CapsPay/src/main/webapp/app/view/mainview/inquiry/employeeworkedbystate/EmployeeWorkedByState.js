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
	items : [
	         
		       {
		    	   region : 'north',
		    	   xtype : 'form',
		    	   reference : 'empWorkedByStateForm',
		    	   layout : 'column',
		    	   items : [
		    	            //////////////////////////////First column starts here //////////////////////////////////////////  
		    	            {
		    		   columnWidth : 0.40,
		    		   xtype : 'container',
		    		   modelName :'CapsPay.model.inquiry.EmployeeWorkedByState',
		    		   margin : '5 0 0 10',
		    		   maxWidth : 400,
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
							allowBlank : false,
//							vtype : 'ssn',
//							plugins: [new Ux.InputTextMask('(99) 9999-9999')]
							//value:'___-__-____',
							width : '100%',
							maxWidth : 100,
							name : 'ssn',
							maskType: 'ssn',
							maskRe: /[+0-9]/,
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
					    style : 'visibility:hidden;'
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
						xtype : 'combo',
						fieldLabel : 'Office',
						width : '100%',
						valueField : 'officeId',
						displayField : 'processCenterName',
						queryMode : 'local',
						labelSeparator : '',
						reference : 'employeeWorkedByStateOfficeCombo',
						maxWidth : 260,
						listConfig : {
							minWidth : 180
						},
						bind : {
							store : '{OfficeComboList}'
						},
						name : 'officeId',
						listeners : {
							select : 'onSelect'
						}
					},
			        {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'State',
						labelSeparator : '',
						maxWidth : 364,
						bind : {
							store : '{stateComboList}'
						},
						listConfig : {
							minWidth : 200
						},
						valueField : 'state',
						displayField : 'state',
						queryMode : 'local',
						reference : 'stateCombo',
						tpl: Ext.create('Ext.XTemplate',
				                  '<tpl for=".">',
				                   '<div class="x-boundlist-item">',
				                     '{state} - {name}',
				                   '</div>',
				                  '</tpl>'
						),
						name : 'state',
						listeners : {
							select : 'onSelect'
						}
					},
					{
						xtype : 'tbspacer',
						height : 30
					},
					{
						xtype : 'radiogroup',
						//anchor : '35%',
						fieldLabel : 'None',
						labelStyle : 'visibility : hidden;',
						labelWidth : 95,
						// Arrange radio buttons into 3 columns, distributed
						// vertically
						//columns : 3,
						//vertical : true,
						layout : 'hbox',
						items : [ {
							boxLabel : 'Show Daily Totals',
							name : 'showTotals',
							inputValue : 'showDailyTotal',
							checked : true
						}, {
							boxLabel : 'Show Weekly Totals',
							name : 'showTotals',
							inputValue : 'showWeeklyTotal',
							reference : 'showWeekly',
							margin : '0 4 0 10'
						}],
						listeners : {
							change : 'onSelect'
						}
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
							name : 'workDateFrom',
							listeners : {
								specialkey : 'onEnterClick'
							}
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
							name : 'workDateTo',
							listeners : {
								specialkey : 'onEnterClick'
							}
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
					},
					{
						xtype : 'radiogroup',
						//anchor : '35%',
						fieldLabel : 'End of Week',
						labelSeparator : '',
						labelWidth : 115,
						layout : 'hbox',
						items : [ {
							boxLabel : 'Sunday',
							name : 'endOfWeek',
							inputValue : 'sunday',
							checked : true
						}, {
							boxLabel : 'Saturday',
							margin : '0 0 0 10',
							name : 'endOfWeek',
							inputValue : 'saturday'
						}],
						listeners : {
							change : 'onSelectWeek'
						}
					}]
		    		  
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
		   		},
		   			{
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
	         
	/*Grid List Starts here*/
	     {
		xtype : 'customgrid',
		viewConfig : {
			// based upon adjustment change the row
			// color of grid row
			getRowClass : function(record, rowIndex, rowParams, store) {
				if (record.get('isAdjustment') == 1) {
					if (record.get('checkNumbersAssigned') == 1) {
						return 'bw-grid-adjustment-cp';
					} else {
						return 'bw-grid-adjustment';
					}
				} else {
					if (record.get('checkNumbersAssigned') == 1) {
						return 'bw-grid-cp';
					} else {
						return 'bw-grid-open';
					}
				}
			}
		},
		region : 'center',
		titleText : 'Employee Worked By State Inquiry',
		reference : 'employeeWorkedByStateGrid',
		enablePaging : {
			storeName : '{employeeWorkedByStateList}'
		},
		
		dockedItems : [ {
			xtype : 'toolbar',
			dock : 'bottom',
			layout : 'hbox',
			style : 'background-color:white;',
			padding : '5 0 0 0',
			/*defaults:{
				labelSeparator : ''
			},*/
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Total Units',
				labelStyle : 'font-weight : bold',
				labelWidth : 80,
				value : '0.00',
				reference : 'dspTotalUnits'
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 20',
				labelStyle : 'font-weight : bold',
				labelWidth : 80,
				value : '0.00',
				fieldLabel : 'Total Days',
				reference : 'dspTotalDays'
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 20',
				labelStyle : 'font-weight : bold',
				labelWidth : 60,				
				value : '0.00',
				fieldLabel : 'Gross',
				reference : 'dspGross'
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 20',
				labelStyle : 'font-weight : bold',
				labelWidth : 75,
				value : '0.00',
				fieldLabel : 'Taxable',
				reference : 'dspTaxable'
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 20',
				labelStyle : 'font-weight : bold',
				labelWidth : 85,
				value : '0.00',
				fieldLabel : 'Non-Taxable',
				reference : 'dspNonTaxable'
			} ]
		} ],
		
		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, /*{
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
		},*/ {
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
			minWidth : 40
		}, {
			text : 'Gross Dollars',
			dataIndex : 'grossAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			minWidth : 100
		}, {
			text : 'Work Days',
			dataIndex : 'workDays',
			// flex : 1,
			minWidth : 90
		}, {
			text : 'Taxable Gross',
			dataIndex : 'taxableGross',
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			minWidth : 120
		}, {
			text : 'Non-Taxable Gross',
			dataIndex : 'nonTaxableGross',
			renderer:  Ext.util.Format.numberRenderer('0.00'),
		    flex : 1,
			minWidth : 140
		}],
		bind : {
			store : '{employeeWorkedByStateList}'
		},
		listeners : {
			itemdblclick : 'onRowDoubleClick'
			
		},
		//flex : 1,
		split : true
	} ],
	listeners : {
		afterrender : 'onEmployeeWorkedByStateViewRender',
		itemdblclick : 'onRowDoubleClick'
		
	}
});

