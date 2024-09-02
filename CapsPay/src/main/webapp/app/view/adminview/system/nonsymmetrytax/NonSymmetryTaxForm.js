/**
 * This is NonSymmetry Tax form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTaxForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm', 'Ext.ux.form.ItemSelector'],
	xtype : 'system-nonsymmetrytaxform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : '5 10 5 10',
	layout : {
		type : 'vbox',
		align : 'stretch'
	},
	fieldDefaults : {
		labelWidth : 130,
		labelSeparator : ''
	},
	items : [{
		xtype : 'form',
		border : false,
		reference : 'nonSymmetryTax',
		items : [
		/* hidden field value is used to save the form */
		{
			xtype : 'customtextfield',
			fieldLabel : 'NonSymmetryTaxId',
			reference : 'txtNonSymmetryTaxId',
			name : 'nonSymmetryTaxId',
			hidden : true
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'UpdateCount',
			hidden : true,
			name : 'updateCount'
		},
		/* end */
		{
			xtype : 'container',
			layout : {
				type : 'column'
			},
			items : [{
				columnWidth : 0.50,
				xtype : 'container',
				maxWidth : 450,
				layout : {
					type : 'vbox',
					pack : 'start',
					align : 'stretch'
				},
				items : [{
					xtype : 'container',

					layout : {
						type : 'hbox'
					},
					items : [{
						xtype : 'combo',
						selectOnFocus : true,
						valueField : 'taxTypeId',
						displayField : 'description',
						queryMode : 'local',
						bind : {
							store : '{taxTypeCombolist}'
						},
						flex : 1,
						reference : 'taxTypeCombo',
						fieldLabel : 'Tax Type',
						allowBlank : false,
						name : 'taxTypeId',
						listeners : {
							change : 'onTaxTypeSelect'
						}
					}, {
						xtype : 'button',
						iconCls : 'magnifier-icon',
						tooltip : 'Find TaxType',
						width : 25,
						height : 25,
						listeners : {
							click : 'onFindTaxTypeBtnClick'
						}
					}]
				}, {
					xtype : 'container',
					margin : '5 0 5  0',
					layout : {
						type : 'hbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'checkbox',
						fieldLabel : 'Is Active',
						inputValue : 1,
						uncheckedValue : 0,
						width : 235,
						name : 'isActive',
						checked : true,
						listeners : {
							change : 'onActiveChecked'
						}
					}, {
						xtype : 'datefield',
						allowBlank : false,
						flex : 1,
						labelWidth : 100,
						format : Helper.getDefaultDateFormat(),
						reference : 'effectiveDateField',
						fieldLabel : 'Effective Date',
						name : 'effectiveDate'
					}]
				}, {
					xtype : 'container',
					margin : '5 0 5  0',
					layout : {
						type : 'hbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'EOR',
						maxWidth : 215,
						valueField : 'eorId',
						displayField : 'corpCode',
						queryMode : 'local',
						bind : {
							store : '{eorList}'
						},
						reference : 'eorCmb',
						name : 'eorId',
						listeners : {
							change : 'onEorSelect'
						}
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Tax Incentive Only',
						name : 'isTaxIncentiveOnly',
						labelWidth : 150,
						inputValue : 1,
						uncheckedValue : 0,
						margin : '5 0 0 20'						
					}]
				}, {
					xtype : 'container',
					margin : '5 0 5  0',
					layout : {
						type : 'hbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'checkbox',
						fieldLabel : 'Tax Relief',
						inputValue : 1,
						uncheckedValue : 0,
						width : 235,
						name : 'isTaxRelief',
						reference : 'taxReliefCb',
						listeners : {
							change : 'onTaxReliefChecked'
						}
					}, {
						xtype : 'customnumberfield',
						width : 180,
						decimalPrecision : 6,
						labelWidth : 100,
						maxValue : 100,
						disabled : true,
						reference : 'taxReliefRateField',
						fieldLabel : 'Tax Relief %',
						name : 'taxReliefRate'
					}]
					
				}]
			}, {
				columnWidth : 0.50,
				xtype : 'container',
				maxWidth : 500,
				margin : '0 0 0 20',
				layout : {
					type : 'vbox',
					pack : 'start',
					align : 'stretch'
				},
				items : [{
					xtype : 'container',
					layout : {
						type : 'hbox'
					},
					defaults : {
						labelWidth : 150
					},
					items : [{
						xtype : 'combo',
						selectOnFocus : true,
						valueField : 'taxTypeId',
						displayField : 'description',
						queryMode : 'local',
						bind : {
							store : '{taxTypeCombolist}'
						},
						listConfig : {
							minWidth : 650
						},
						flex : 1,
						reference : 'taxTypeReplaceCombo',
						fieldLabel : 'Tax Type to Replace',
						name : 'taxTypeToReplaceId',
						listeners : {
							change : 'onTaxTypeReplaceSelect'
						}
					}, {
						xtype : 'button',
						iconCls : 'magnifier-icon',
						tooltip : 'Find TaxType',
						width : 25,
						height : 25,
						listeners : {
							click : 'onFindTaxTypeReplaceBtnClick'
						}
					}]
				}, {
					xtype : 'container',
					margin : '0 0 5 0',
					layout : {
						type : 'hbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'checkbox',
						labelWidth : 150,
						inputValue : 1,
						uncheckedValue : 0,
						margin : '5 0 0 0',
						width : 240,
						fieldLabel : 'Replace Other Local Tax',
						name : 'isReplaceOtherLocalTax'
					}, {
						xtype : 'checkbox',
						labelWidth : 150,
						inputValue : 1,
						uncheckedValue : 0,
						margin : '5 0 0 20',
						fieldLabel : 'Head Tax',
						name : 'isHeadTax'
					}]
				}, {
					xtype : 'container',
					margin : '0 0 5 0',
					layout : {
						type : 'hbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'checkbox',
						labelWidth : 150,
						inputValue : 1,
						uncheckedValue : 0,
						margin : '5 0 0 0',
						width : 240,
						fieldLabel : 'Is Client List Exempt',
						name : 'isExcludeClient'
					}, {
						xtype : 'checkbox',
						labelWidth : 150,
						inputValue : 1,
						uncheckedValue : 0,
						margin : '5 0 0 20',
						fieldLabel : 'Allow EOR Opt Out',
						name : 'isAllowEOROptOut'
					}]
				},  {
					xtype : 'container',
					margin : '0 0 5 0',
					layout : {
						type : 'hbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'datefield',
						allowBlank : false,
						labelWidth : 150,
						maxWidth : 240,
						format : Helper.getDefaultDateFormat(),
						disabled : true,
						reference : 'taxReliefEffectiveDateField',
						fieldLabel : 'Tax Relief Effective Date',
						name : 'taxReliefEffectiveDate'
					}, {
						xtype : 'checkbox',
						labelWidth : 150,
						inputValue : 1,
						uncheckedValue : 0,
						margin : '5 0 0 20',
						fieldLabel : 'Calc On Handling Fee',
						name : 'isCalcOnHandlingFee'
						
					}]
				}]
			}]
		}, {
			xtype : 'container',
			border : false,
			maxWidth : 930,
			height : 180,
			layout : 'fit',
			items : [{
				xtype : 'itemselector',
				submitValue : false,
				id : 'nonSymmetricTaxClient-itemSelector',
				reference : 'clientItemSelectorField',
				border : false,
				anchor : '100%',
				buttons : ['add', 'remove'],
				store : {
					model : 'CapsPay.model.client.Clients',
					autoLoad : false,
					autoDestroy : true,
					proxy : {
						type : 'ajax',
						url : 'clientsController/getClientItemSelectorList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				displayField : 'clientName',
				valueField : 'clientId',
				name : 'clientId',
				msgTarget : 'side',
				fromTitle : 'Unselected Client List',
				toTitle : 'Selected Client List'
			}]
		}, {
			xtype : 'container',
			layout : {
				type : 'column'
			},
			items : [{
				columnWidth : 0.50,
				xtype : 'container',
				maxWidth : 450,
				margin : '10 0 0 0',
				layout : {
					type : 'vbox',
					pack : 'start',
					align : 'stretch'
				},
				fieldDefaults : {
					labelWidth : 130
				},
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'employeeTypeId',
					displayField : 'employeeTypeDescription',
					queryMode : 'local',
					bind : {
						store : '{employeeTypelist}'
					},
					fieldLabel : 'Employee Type',
					listConfig : {
						minWidth : 450
					},
					multiSelect : true,
					reference : 'employeeTypeCmb',
					name : 'employeeTypeId',
					listConfig : {
						minWidth : 430,
						getInnerTpl : function() {
							return '<div class="x-combo-list-item"><img src="' + Ext.BLANK_IMAGE_URL + '" class="chkCombo-default-icon chkCombo" /> {employeeTypeDescription} </div>';
						}
					}
				}, {
					xtype : 'container',
					margin : '5 0 0 0',
					layout : {
						type : 'column'
					},
					items : [{
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Calc By',
						listConfig : {
							minWidth : 100
						},
						bind : {
							store : '{calcByList}'
						},
						valueField : 'calcByValue',
						displayField : 'calcByDescription',
						queryMode : 'local',
						maxWidth : 215,
						name : 'calculateBy'
					}, {
						xtype : 'checkbox',
						margin : '0 10 0 20',
						inputValue : 1,
						uncheckedValue : 0,
						fieldLabel : 'Is Based On Worked Hours',
						name : 'isBasedOnWorkedHours'
					}]
				}, {
					xtype : 'customnumberfield',
					maxWidth : 215,
					decimalPrecision : 6,
					reference : 'taxRateField',
					fieldLabel : 'Tax Rate',
					name : 'taxRate'
				}, {
					xtype : 'container',
					layout : {
						type : 'hbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'checkbox',
						inputValue : 1,
						uncheckedValue : 0,
						width : 215,
						fieldLabel : 'Is Based on Location',
						name : 'isBasedOnLocation'
					}, {
						xtype : 'checkbox',
						inputValue : 1,
						uncheckedValue : 0,
						margin : '0 0 0 20',
						flex : 1,
						fieldLabel : 'Is Credit FWT',
						name : 'isCreditFWT'
					}]
				}]
			}, {
				columnWidth : 0.50,
				xtype : 'container',
				maxWidth : 500,
				margin : '10 0 0 20',
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					columnWidth : 0.50,
					xtype : 'container',
					margin : '0 10 0 0',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					defaults : {
						labelWidth : 150
					},
					items : [{
						xtype : 'combo',
						selectOnFocus : true,
						valueField : 'citizenId',
						displayField : 'citizenDes',
						queryMode : 'local',
						value : ['C', 'G', 'A', 'N'],
						bind : {
							store : '{employeeCitizenStatusList}'
						},
						fieldLabel : 'Citizen Status',
						listConfig : {
							minWidth : 235
						},
						multiSelect : true,
						reference : 'citizenStatusCmb',
						name : 'citizenId',
						listConfig : {
							minWidth : 235,
							getInnerTpl : function() {
								return '<div class="x-combo-list-item"><img src="' + Ext.BLANK_IMAGE_URL + '" class="chkCombo-default-icon chkCombo" /> {citizenDes} </div>';
							}
						}
					},{
						xtype : 'checkbox',
						inputValue : 1,
						uncheckedValue : 0,
						width : 235,
						fieldLabel : 'Calc On Expense',
						name : 'isCalcOnExpense' 
					},{
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Calc On',
						listConfig : {
							minWidth : 200
						},
						bind : {
							store : '{calcOnList}'
						},
						valueField : 'calcOnValue',
						displayField : 'calcOnDescription',
						queryMode : 'local',
						name : 'calculateOn'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Country',
						forceSelection : true,
						margin : '9 0 0 0',
						listConfig : {
							minWidth : 200
						},
						bind : {
							store : '{countryList}'
						},
						value : 'US',
						valueField : 'iso',
						displayField : 'name',
						queryMode : 'local',
						name : 'country',
						reference : 'countryCombo',
						listeners : {
							change : 'onCountrySelect'
						}
					}, {
						xtype : 'checkbox',
						inputValue : 1,
						uncheckedValue : 0,
						margin : '9 0 0 0',
						fieldLabel : 'Is EOR Tax',
						name : 'isEorTax'
					}]
				}, {
					columnWidth : 0.50,
					xtype : 'container',
					margin : '0 0 0 10',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					defaults : {
						labelWidth : 150
					},
					items : [{
						xtype : 'combo',
						valueField : 'workersCompensationType',
						displayField : 'workersCompensationType',
						queryMode : 'local',
						bind : {
							store : '{workersCompensationCombolist}'
						},
						listConfig : {
							minWidth : 200
						},
						selectOnFocus : true,
						fieldLabel : 'Workers Comp',
						name : 'workersCompensationTypeCode'
					}, {
						xtype : 'combo',
						valueField : 'workersCompensationType',
						displayField : 'workersCompensationType',
						queryMode : 'local',
						bind : {
							store : '{workersCompensationCombolist}'
						},
						listConfig : {
							minWidth : 200
						},
						selectOnFocus : true,
						fieldLabel : 'Exclude Workers Comp',
						name : 'excludeWorkersCompensationTypeCode'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'State',
						margin : '10 0 0 0',
						bind : {
							store : '{stateComboList}'
						},
						listConfig : {
							minWidth : 200
						},
						valueField : 'state',
						displayField : 'state',
						tpl : Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{state} - {name}', '</div>', '</tpl>'),
						queryMode : 'local',
						reference : 'cmbState',
						name : 'state'
					}, {
						xtype : 'checkbox',
						inputValue : 1,
						uncheckedValue : 0,
						margin : '10 0 0 0',
						fieldLabel : 'Is Billing Tax',
						name : 'isBillingTax'
					},{
						xtype : 'checkbox',
						inputValue : 1,
						uncheckedValue : 0,
						margin : '10 0 0 0',
						fieldLabel : 'Calc On Invoice Amount',
						name : 'isCalcOnInvoiceAmount'
					}]
				}]
			}]
		}, {
			xtype : 'container',
			layout : {
				type : 'column'
			},
			items : [{
				columnWidth : 0.50,
				xtype : 'container',
				maxWidth : 450,
				layout : 'column',
				items : [{
					columnWidth : .50,
					xtype : 'container',
					margin : '0 10 0 0',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'customnumberfield',
						fieldLabel : 'Wage Min D',
						name : 'wageMinimumDay'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Wage Min W',
						name : 'wageMinimumWeek'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Wage Min SM',
						name : 'wageMinimumSemiMonthly'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Wage Min Q',
						name : 'wageMinimumQuarterly'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Wage Min SA',
						name : 'wageMinimumSemiAnnual'
					},{
						xtype : 'customnumberfield',
						fieldLabel : 'Flat Cap D',
						name : 'flatCapDaily'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Flat Cap W',
						name : 'flatCapWeekly'
					}]
				}, {
					columnWidth : .50,
					xtype : 'container',
					margin : '0 0 0 10',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'customnumberfield',
						fieldLabel : 'Wage Base D',
						name : 'wageBaseDay'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Wage Base W',
						name : 'wageBaseWeek'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Wage Base SM',
						name : 'wageBaseSemiMonthly'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Wage Base Q',
						name : 'wageBaseQuarterly'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Wage Base SA',
						name : 'wageBaseSemiAnnual'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Flat Cap BW',
						name : 'flatCapBiWeekly'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Flat Cap SM',
						name : 'flatCapSemiMonthly'
					}]
				}]
			}, {
				columnWidth : 0.50,
				xtype : 'container',
				maxWidth : 500,
				margin : '0 0 0 20',
				layout : 'column',
				defaults : {
					labelWidth : 150
				},
				items : [{
					columnWidth : .50,
					xtype : 'container',
					margin : '0 10 0 0',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					defaults : {
						labelWidth : 150
					},
					items : [{
						xtype : 'displayfield',
						style : 'visibility : hidden;',
						fieldLabel : 'Blank'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Wage Min BW',
						name : 'wageMinimumByWeekly'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Wage Min M',
						name : 'wageMinimumMonthly'
					}, {
						xtype : 'displayfield',
						style : 'visibility : hidden;',
						fieldLabel : 'Blank'
					}, {
						xtype : 'customnumberfield',
						cls : 'taxCls',
						fieldLabel : 'Wage Min A',
						name : 'wageMinimumAnnual'
					},{
						xtype : 'customnumberfield',
						fieldLabel : 'Flat Cap M',
						name : 'flatCapMonthly'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Flat Cap Q',
						name : 'flatCapQuarterly'
					}]
				}, {
					columnWidth : .50,
					xtype : 'container',
					margin : '0 0 0 10',
					xtype : 'container',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					defaults : {
						labelWidth : 150
					},
					items : [{
						xtype : 'displayfield',
						style : 'visibility : hidden;',
						fieldLabel : 'Blank'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Wage Base BW',
						name : 'wageBaseByWeekly'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Wage Base M',
						name : 'wageBaseMonthly'
					}, {
						xtype : 'displayfield',
						style : 'visibility : hidden;',
						fieldLabel : 'Blank'
					}, {
						xtype : 'customnumberfield',
						cls : 'taxCls',
						fieldLabel : 'Wage Base A',
						name : 'wageBaseAnnual'
					},{
						xtype : 'customnumberfield',
						fieldLabel : 'Flat Cap SA',
						name : 'flatCapSemiAnnual'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Flat Cap A',
						name : 'flatCapAnnual'
					}]
				}]
			}]
		}]
	}, {
		xtype : 'form',
		border : false,
		reference : 'nonSymmetryTaxClientForm',
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'NonSymmetryTaxClient Id',
			name : 'nonSymmetryTaxClientId',
			hidden : true
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'NonSymmetryTaxId',
			name : 'nonSymmetryTaxId',
			hidden : true
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'UpdateCount',
			hidden : true,
			name : 'updateCount'
		}]
	},
	{
		xtype : 'form',
		border : false,
		reference : 'nonSymmetryTaxEmployeeTypeForm',
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'nonSymmetryTaxEmployeeType Id',
			name : 'nonSymmetryTaxEmployeeTypeId',
			hidden : true
		}]
	},
	// //////////////////////item 3 end ////////////////////////////////////////////
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
		}, {
			xtype : 'displayfield',
			labelSeparator : '',
			margin : '0 0 0 10',
			labelWidth : 15,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			name : 'updateDatetime'
		}]
	},{
			xtype : 'form',
			border : false,
			reference : 'nonSymmetryTaxCitizenStatusForm',
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'nonSymmetryTaxCitizenStatus Id',
				name : 'nonSymmetryTaxCitizenStatusId',
				hidden : true
			}]
		}]
});
