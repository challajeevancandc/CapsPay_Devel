/**
 * Main's eor - Eor Employee -> Deductions view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeDeductions', {
	extend : 'Ext.form.Panel',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters'],
	xtype : 'eoremployee-deductions',
	// added property to get the grid object and form dynamically
	gridReference : 'eoremployeedeductionsGrid',
	formReference : 'eoremployeedeductionsForm',
	bodyPadding : '10 10 20 10',
	autoScroll : true,
	// End
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'form',
		border : false,
		// reference : 'eorEmployeeDeductionsForm',
		bodyPadding : 5,
		margin : '5 0 0 0',
		defaults : {
			labelSeparator : '',
			labelWidth : 120
		},
		layout : {
			type : 'vbox',
			align : 'stretch',
			pack : 'start'
		},
		items : [{
			xtype : 'customgrid',
			reference : 'eorEmployeeDeductionGrid',
			modelName : 'CapsPay.model.eor.EorEmployeeDeduction',
			enableGridFilter : true,
			// margin : '5 0 0 0',
			// width : '85%',
			height : 150,
			border : true,
			autoScroll : true,
			columns : [{
				text : 'Priority',
				dataIndex : 'priority',
				filterField : true,
				// flex : 1,
				minWidth : 70
			}, {
				text : 'Effective Date',
				dataIndex : 'effectiveDate',
				filterField : true,
				// flex : 1,
				minWidth : 110
			}, {
				text : 'Deduction Type',
				dataIndex : 'deductionType',
				filterField : true,
				// flex : 1,
				minWidth : 120
			}, {
				text : 'Description',
				dataIndex : 'description',
				filterField : true,
				flex : 1,
				minWidth : 320
			}, {
				text : 'Client Name',
				dataIndex : 'clientName',
				filterField : true,
				// flex : 1,
				minWidth : 220
			}, {
				text : 'Amt/Pct',
				dataIndex : 'calculateRate',
				filterField : true,
				// flex : 1,
				minWidth : 90,
				renderer : Ext.util.Format.numberRenderer('0.0000')
			}, {
				text : 'YTD Limit',
				dataIndex : 'capYtdAmount',
				filterField : true,
				// flex : 1,
				minWidth : 90,
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				text : 'Top Up Limit',
				dataIndex : 'topUpLimit',
				filterField : true,
				// flex : 1,
				minWidth : 100,
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				text : 'Monthly Limit',
				dataIndex : 'capMonthAmount',
				filterField : true,
				// flex : 1,
				minWidth : 100,
				renderer : Ext.util.Format.numberRenderer('0.00')
			}, {
				text : 'Active',
				dataIndex : 'isActive',
				filterField : {
					xtype : 'combobox',
					store : [['=0', '0'], ['=1', '1']]
				},
				// flex : 1,
				minWidth : 70
			}],
			bind : {
				store : '{eorEmployeeDeductionListTab}'
			},
			/*
			 * listeners : { itemclick : 'onGridRecordSelect' },
			 */
			flex : 0.5,
			split : true
		}, {
			xtype : 'form',
			border : false,
			height : 450,
			reference : 'eorEmployeeDeductionForm',
			url : 'eorEmployeeController/saveOrUpdateEorEmployeeDeduction',
			items : [{
				xtype : 'fieldcontainer',
				margin : '5 0 0 0',
				layout : {
					type : 'hbox',
					pack : 'center'
				},
				items : [{
					xtype : 'button',
					text : 'Add / Update',
					reference : 'addEorEmployeeDeduction',
					handler : 'onAddUpdateEorEmployeeDeductionBtnClick'// onSaveBtnClick
				}, {
					xtype : 'button',
					text : 'Clear',
					margin : '0 0 0 10',
					handler : 'onClearEorEmployeeDeductionBtnClick'
				}, {
					xtype : 'button',
					text : 'Delete',
					disabled : true,
					reference : 'deleteEorEmployeeDeduction',
					margin : '0 0 0 10',
					handler : 'onDeleteEorEmployeeDeductionBtnClick'
				}]
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : {
					type : 'hbox',
					pack : 'start'
				},
				defaults : {
					labelSeparator : ''
				},
				items : [{
					xtype : 'customtextfield',
					fieldLabel : 'EorEmployeeDeduction Id',
					hidden : true,
					name : 'eorEmployeeDeductionId',
					anchor : '70%'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Invoice Group Id',
					hidden : true,
					name : 'invoiceGroupId',
					anchor : '70%'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'UpdateCount',
					hidden : true,
					name : 'updateCount',
					anchor : '70%'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Deduction Type',
					valueField : 'deductionTypeId',
					displayField : 'deductionTypeDescription',
					queryMode : 'local',
					labelWidth : 150,
					forceSelection : true,
					anchor : '30%',
					width : 300,
					margin : '5 0 0 0',
					allowBlank : false,
					bind : {
						store : '{deductionTypeComboList}'
					},
					listConfig : {
						minWidth : 200
					},
					reference : 'deductionTypeCombo',
					name : 'deductionTypeId',
					listeners : {
						change : 'onEorEmployeeDeductionTypeSelect'
					}
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Description',
					labelWidth : 100,
					margin : '5 0 0 10',
					anchor : '40%',
					width : 280,
					reference : 'deductionDescriptionDsp',
					name : 'description'
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Allow 401k Catch-up',
					inputValue : 1,
					uncheckedValue : 0,
					labelWidth : 140,
					margin : '5 0 0 20',
					width : 200,
					reference : 'rfAllow401KCatchUp',
					name : 'isAllow401KCatchUp',
					hidden : true,
					listeners : {
						change : 'onAllow401KCatchUpChange'
					}
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Highly Compensated',
					inputValue : 1,
					uncheckedValue : 0,
					labelWidth : 140,
					margin : '5 0 0 10',
					width : 200,
					reference : 'rfHighlyCompensated',
					name : 'isHighlyCompensated',
					hidden : true
				}]
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : {
					type : 'hbox',
					pack : 'start'
				},
				defaults : {
					labelSeparator : ''
				},
				items : [{
					xtype : 'datefield',
					fieldLabel : 'Effective Date',
					labelWidth : 150,
					anchor : '30%',
					width : 300,
					format : Helper.getDefaultDateFormat(),
					value : new Date(),
					// margin : '0 0 0 10',
					name : 'effectiveDate'
				}, {
					xtype : 'numberfield',
					fieldLabel : 'Priority',
					labelWidth : 100,
					hideTrigger : true,
					margin : '0 0 0 10',
					anchor : '25%',
					width : 200,
					minValue : 1,
					value : 1,
					reference : 'deductionPriority',
					name : 'priority'
				}, {
					xtype : 'label',
					text : 'Billable Deduction',
					reference : 'lblBillableDeduction',
					margin : '3 0 0 10',
					hidden : true
				}, {
					xtype : 'tbspacer',
					width : 100
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Restrict to Client',
					inputValue : 1,
					uncheckedValue : 0,
					labelWidth : 120,
					margin : '0 0 0 10',
					anchor : '20%',
					width : 150,
					reference : 'rfRestrictToClient',
					name : 'isRestrictToClient',
					listeners : {
						change : 'isRestrictToClientChecked'
					}
				}, {
					xtype : 'tbspacer',
					width : 100
				}]
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelAlign : 'top',
					width : '7%',
					labelSeparator : ''
				},
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Client List',
					valueField : 'clientId',
					displayField : 'clientName',
					queryMode : 'local',
					// labelWidth : 120,
					labelAlign : 'top',
					forceSelection : true,
					hidden : true,
					width : '30%',
					width : 300,
					// margin : '5 0 0 0',
					bind : {
						store : '{clientTKComboList}'
					},
					reference : 'clientCombo',
					name : 'clientId',
					listeners : {
						select : 'onClientSelect',
						specialkey : 'onClientEnter'
					}
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Tk 1',
					hidden : true,
					reference : 'tk1',
					labelAlign : 'top',
					margin : '0 0 0 10',
					width : 100,
					maxLength : 20,
					name : 'tk1Value'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Tk 2',
					hidden : true,
					reference : 'tk2',
					labelAlign : 'top',
					width : 100,
					maxLength : 15,
					margin : '0 0 0 5',
					name : 'tk2Value'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Tk 3',
					hidden : true,
					reference : 'tk3',
					labelAlign : 'top',
					width : 100,
					maxLength : 15,
					margin : '0 0 0 5',
					name : 'tk3Value'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Tk 4',
					hidden : true,
					reference : 'tk4',
					labelAlign : 'top',
					width : 100,
					maxLength : 15,
					margin : '0 0 0 5',
					name : 'tk4Value'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Tk 5',
					hidden : true,
					reference : 'tk5',
					labelAlign : 'top',
					width : 100,
					maxLength : 15,
					margin : '0 0 0 5',
					name : 'tk5Value'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Tk 6',
					hidden : true,
					reference : 'tk6',
					labelAlign : 'top',
					width : 100,
					maxLength : 15,
					margin : '0 0 0 5',
					name : 'tk6Value'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Tk 7',
					hidden : true,
					reference : 'tk7',
					labelAlign : 'top',
					width : 100,
					maxLength : 15,
					margin : '0 0 0 5',
					name : 'tk7Value'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Tk 8',
					hidden : true,
					reference : 'tk8',
					labelAlign : 'top',
					width : 100,
					maxLength : 15,
					margin : '0 0 0 5',
					name : 'tk8Value'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Tk 9',
					hidden : true,
					reference : 'tk9',
					labelAlign : 'top',
					width : 100,
					maxLength : 15,
					margin : '0 0 0 5',
					name : 'tk9Value'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Tk 10',
					hidden : true,
					reference : 'tk10',
					labelAlign : 'top',
					width : 100,
					maxLength : 15,
					margin : '0 0 0 5',
					name : 'tk10Value'
				}]
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : {
					type : 'hbox',
					pack : 'start'
				},
				items : [{
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 150,
						labelSeparator : ''
					},
					items : [{
						xtype : 'checkbox',
						fieldLabel : 'Active',
						inputValue : 1,
						uncheckedValue : 0,
						anchor : '30%',
						width : 300,
						checked : true,
						reference : 'rfDeductionActive',
						// margin : '0 0 0 10',
						name : 'isActive',
						listeners : {
							change : 'deductionActiveCheckOrNot'
						}
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Calculate On',
						valueField : 'calcOnValue',
						displayField : 'calcOnDescription',
						queryMode : 'local',
						forceSelection : true,
						anchor : '30%',
						width : 300,
						// margin : '0 0 0 20',
						bind : {
							store : '{deductionCalcOnList}'
						},
						reference : 'calculateOnCmb',
						name : 'calculateOn',
						listeners : {
							change : 'onEorDeductionCalculateOnSelect'
						}
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'When to deduct',
						valueField : 'whentoDeduct',
						displayField : 'whentoDeductDesc',
						queryMode : 'local',
						forceSelection : true,
						anchor : '30%',
						width : 300,
						// margin : '0 0 0 20',
						bind : {
							store : '{deductionWhentoDeductList}'
						},
						reference : 'payCycleCmb',
						name : 'payCycle'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Cap Lifetime Amount',
						hideTrigger : true,
						// margin : '0 0 0 10',
						anchor : '25%',
						width : 250,
						allowBlank : false,
						reference : 'nfCapLifetimeAmount',
						name : 'capLifetimeAmount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Cap Month Amount',
						hideTrigger : true,
						// margin : '0 0 0 10',
						anchor : '25%',
						width : 250,
						allowBlank : false,
						reference : 'nfCapMonthAmount',
						name : 'capMonthAmount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Employer Match Amount',
						hideTrigger : true,
						// margin : '0 0 0 10',
						anchor : '25%',
						width : 250,
						name : 'employeeMatchAmount'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Bank Account',
						hideTrigger : true,
						// margin : '0 0 0 10',
						anchor : '30%',
						width : 300,
						maxLength : 20,
						reference : 'bankAccount',
						name : 'bankAccount'
					}]
				}, {
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 150,
						labelSeparator : ''
					},
					items : [{
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Inactive Reason',
						valueField : 'inactive',
						displayField : 'inactiveDescription',
						queryMode : 'local',
						forceSelection : true,
						disabled : true,
						anchor : '30%',
						width : 300,
						margin : '0 0 0 10',
						bind : {
							store : '{deductionInactiveReasonList}'
						},
						reference : 'deductionInActiveReasonCmb',
						name : 'inActiveReason'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Calculate By',
						valueField : 'calcByValue',
						displayField : 'calcByDescription',
						queryMode : 'local',
						forceSelection : true,
						anchor : '30%',
						width : 300,
						margin : '5 0 0 10',
						bind : {
							store : '{deductionCalcByList}'
						},
						reference : 'calculateByCmb',
						name : 'calculateBy'
					}, {
						xtype : 'customnumberfield',
						decimalPrecision : 0,
						fieldLabel : 'Net Check Minimum',
						hideTrigger : true,
						margin : '5 0 0 10',
						anchor : '25%',
						width : 250,
						allowBlank : false,
						reference : 'nfNetCheckMinimum',
						name : 'netCheckMinimum'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Cap YTD Amount',
						hideTrigger : true,
						margin : '5 0 0 10',
						allowBlank : false,
						anchor : '25%',
						width : 250,
						reference : 'nfCapYtdAmount',
						name : 'capYtdAmount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Cap Check Amount',
						hideTrigger : true,
						margin : '5 0 0 10',
						allowBlank : false,
						anchor : '25%',
						width : 250,
						reference : 'nfCapCheckAmount',
						name : 'capCheckAmount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Employer Match Percent',
						hideTrigger : true,
						margin : '5 0 0 10',
						anchor : '30%',
						width : 300,
						name : 'employeeMatchPercent'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Bank Route',
						hideTrigger : true,
						margin : '5 0 0 10',
						anchor : '30%',
						width : 300,
						maxLength : 9,
						minLength : 9,
						reference : 'bankRoute',
						name : 'bankRoute'
					}]
				}, {
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 170,
						labelSeparator : ''
					},
					items : [{
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'numberfield',
						fieldLabel : 'Amount / Percentage',
						hideTrigger : true,
						margin : '0 0 0 10',
						anchor : '25%',
						width : 250,
						reference : 'nfCalculateRate',
						name : 'calculateRate'
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Zero Net Check',
						inputValue : 1,
						uncheckedValue : 0,
						anchor : '30%',
						width : 300,
						reference : 'rfZeroNetCheck',
						margin : '5 0 0 10',
						name : 'isZeroNet'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Cap YTD Catch-up Amount',
						hideTrigger : true,
						margin : '5 0 0 10',
						anchor : '25%',
						width : 250,
						name : 'capYtdCatchupAmount',
						reference : 'capYtdCatchupAmount1',
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Cap Work Period Amount',
						hideTrigger : true,
						margin : '5 0 0 10',
						allowBlank : false,
						anchor : '25%',
						width : 250,
						reference : 'nfCapWorkPeriodAmount',
						name : 'capWorkPeriodAmount'
					}]
				}]
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Union',
				labelSeparator : '',
				valueField : 'unionLocalId',
				displayField : 'description',
				queryMode : 'local',
				labelWidth : 150,
				// forceSelection : true,
				anchor : '25%',
				width : 250,
				bind : {
					store : '{unionList}'
				},
				reference : 'unionLocalCombo',
				name : 'unionLocalId',
				listeners : {
					select : 'onUnionSelect',
					specialkey : 'onUnionEnter'
				}
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Restrict to Client Parent',
				inputValue : 1,
				uncheckedValue : 0,
				labelWidth : 150,
				// margin : '0 0 0 10',
				anchor : '20%',
				width : 300,
				reference : 'restrictToParent',
				// margin : '0 0 0 10',
				name : 'isRestrictToClientParent'
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : {
					type : 'hbox',
					pack : 'start'
				},
				defaults : {
					labelSeparator : ''
				},
				items : [{
					xtype : 'customtextfield',
					fieldLabel : 'Vendor Id',
					hidden : true,
					reference : 'txtVendorId',
					name : 'vendorId',
					anchor : '70%'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Vendor Number',
					labelWidth : 150,
					hideTrigger : true,
					// margin : '0 0 0 10',
					anchor : '25%',
					width : 250,
					reference : 'txtVendorNumber',
					name : 'vendorNumber',
					listeners : {
						change : 'onVendorNumberChange',
						specialkey : 'onVendorNumberEnterClick'
					}
				}, {
					xtype : 'button',
					iconCls : 'magnifier-icon',
					tooltip : 'Find Vendor',
					listeners : {
						click : 'onFindVendorBtnClick'
					}
				}, {
					xtype : 'tbspacer',
					width : 30
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Vendor Name',
					labelWidth : 150,
					anchor : '30%',
					width : 300,
					margin : '0 0 0 10',
					reference : 'txtVendorName',
					name : 'vendorName'
				}]
			},{
				xtype : 'textfield',
				fieldLabel : 'Wire Template ID',
				labelWidth : 150,
				minWidth : 120,
				name : 'wireTemplateId',
				reference : 'wireTemplateId',
				maxLength : 10,
				maskRe : /^[a-zA-Z0-9]+$/,
				dataIndex : 'wireTemplateId'
			}, {
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				// anchor : '80%',
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Updated Userid',
					name : 'userId'
				}, {
					xtype : 'tbspacer',
					width : 90
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Update Date',
					name : 'updateDatetime'
				}]
			}]
		},

		// Deduction Notes
		{
			xtype : 'grid',
			reference : 'eorEmployeeDeductionNoteGrid',
			modelName : 'CapsPay.model.common.Notes',
			margin : '10 0 0 0',
			// width : '85%',
			height : 100,
			border : true,
			autoScroll : true,
			columns : [{
				text : 'Comment',
				dataIndex : 'note',
				flex : 1,
				minWidth : 350,
				cellWrap : true
			}, {
				text : 'By',
				dataIndex : 'userId',
				// flex : 1,
				minWidth : 120
			}, {
				text : 'Date',
				dataIndex : 'updateDatetime',
				// flex : 1,
				minWidth : 120
			}],
			bind : {
				store : '{eorEmployeeDeductionNoteList}'
			},
			flex : 1,
			split : true,
			listeners : {
				itemclick : 'onEorEmployeeDeductionNoteSelection'
			}
		}, {
			xtype : 'form',
			border : false,
			reference : 'eorEmployeeDeductionNoteForm',
			url : 'noteController/saveOrUpdateNote',
			items : [{
				xtype : 'fieldcontainer',
				margin : '5 0 0 0',
				layout : {
					type : 'hbox',
					pack : 'center'
				},
				items : [{
					xtype : 'button',
					text : 'Add / Update',
					reference : 'addEorEmployeeDeductionNote',
					handler : 'onAddUpdateEorEmployeeDeductionNoteBtnClick'// onSaveBtnClick
				}, {
					xtype : 'button',
					text : 'Clear',
					margin : '0 0 0 10',
					handler : 'onClearEorEmployeeDeductionNoteBtnClick'
				}, {
					xtype : 'button',
					text : 'Delete',
					margin : '0 0 0 10',
					disabled : true,
					reference : 'deleteEorEmployeeDeductionNote',
					handler : 'onDeleteEorEmployeeDeductionNoteBtnClick'
				}]
			}, {
				xtype : 'hiddenfield',
				fieldLabel : 'Note Id',
				name : 'textId',
				width : '80%'
			}, {
				xtype : 'hiddenfield',
				fieldLabel : 'Update Count',
				name : 'updateCount',
				width : '80%'
			}, {
				xtype : 'customtextarea',
				fieldLabel : 'Note',
				labelAlign : 'top',
				// margin : '5 0 0 0',
				width : '70%',
				allowBlank : false,
				height : '20',
				name : 'note'
			}, {
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				// anchor : '80%',
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Updated Userid',
					name : 'userId'
				}, {
					xtype : 'tbspacer',
					width : 90
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Update Date',
					name : 'updateDatetime'
				}]
			}]
		}]
	}]
});