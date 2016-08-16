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
						type : 'hbox'// ,
					// align : 'stretch'
					},
					items : [/*
								 * { xtype : 'customtextfield', fieldLabel : 'currentTaxTypeId', reference : 'currentTaxTypeId', name : 'currentTaxTypeId', hidden : true },
								 */{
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
						checked : true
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
				},

				{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'EOR',
					maxWidth : 215,
					valueField : 'eorId',
					// forceSelection : true,
					displayField : 'corpCode',
					queryMode : 'local',
					// reference : 'cmbEorList',
					bind : {
						store : '{eorList}'
					},
					reference : 'eorCmb',
					name : 'eorId',
					listeners : {
						change : 'onEorSelect'
					}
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
						type : 'hbox'// ,
					// align : 'stretch'
					},
					defaults : {
						labelWidth : 150
					},
					items : [/*
								 * { xtype : 'customtextfield', fieldLabel : 'currentTaxTypeToReplaceId', reference : 'currentTaxTypeToReplaceId', name : 'currentTaxTypeToReplaceId', hidden : true },
								 */{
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
					xtype : 'checkbox',
					labelWidth : 150,
					inputValue : 1,
					uncheckedValue : 0,
					margin : '5 0 0 0',
					fieldLabel : 'Replace Other Local Tax',
					name : 'isReplaceOtherLocalTax'
				}, {
					xtype : 'checkbox',
					labelWidth : 150,
					inputValue : 1,
					uncheckedValue : 0,
					margin : '5 0 0 0',
					flex : 1,
					fieldLabel : 'Is Client List Exempt',
					name : 'isExcludeClient'
				}]
			}]
		}, {
			xtype : 'container',
			border : false,
			// title: 'ItemSelector Test',
			maxWidth : 930,
			// bodyPadding: 10,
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
				// allowBlank: false,
				msgTarget : 'side',
				fromTitle : 'Unselected Client List',
				toTitle : 'Selected Client List'
			}]
		},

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
				fieldDefaults : {
					labelWidth : 130
				},
				items : [{
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					fieldLabel : 'All Employee Types Except Corps',
					labelWidth : 130,
					reference : 'cbAllEmployeeTypesExceptCorps',
					name : 'isAllEmployeeTypesExceptCorporation',
					listeners : {
						change : 'isAllEmployeeTypesExceptCorporationChecked'
					}
				}, {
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
					// forceSelection : true,
					name : 'calculateBy'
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
						type : 'column'// ,
					// align : 'stretch'
					},
					items : [{
						columnWidth : 0.50,
						xtype : 'container',
						margin : '0 10 0 0',
						layout : {
							type : 'vbox',
							align : 'stretch'
						},
						items : [{
							xtype : 'checkbox',
							inputValue : 1,
							uncheckedValue : 0,
							flex : 1,
							fieldLabel : 'Is Based on Location',
							name : 'isBasedOnLocation'
						}]

					}, {
						columnWidth : 0.50,
						xtype : 'container',
						margin : '0 0 0 10',
						layout : {
							type : 'vbox',
							align : 'stretch'
						},
						items : [{
							xtype : 'checkbox',
							flex : 1,
							inputValue : 1,
							uncheckedValue : 0,
							fieldLabel : 'Is Credit FWT',
							name : 'isCreditFWT'
						}]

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
						valueField : 'employeeTypeId',
						displayField : 'employeeTypeDescription',
						queryMode : 'local',
						bind : {
							store : '{employeeTypelist}',
							disabled : '{cbAllEmployeeTypesExceptCorps.checked}'
						},
						fieldLabel : 'Employee Type',
						listConfig : {
							minWidth : 400
						},
						reference : 'employeeTypeCmb',
						name : 'employeeTypeId'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Calc On',
						margin : '5 0 0 0',
						listConfig : {
							minWidth : 200
						},
						bind : {
							store : '{calcOnList}'
						},
						valueField : 'calcOnValue',
						displayField : 'calcOnDescription',
						queryMode : 'local',
						// forceSelection : true,
						name : 'calculateOn'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Country',
						forceSelection : true,
						margin : '5 0 0 0',
						// allowBlank : false,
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
						fieldLabel : 'Is EOR Tax',
						margin : '5 0 0 0',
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
						margin : '5 0 0 0',
						fieldLabel : 'Exclude Workers Comp',
						name : 'excludeWorkersCompensationTypeCode'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'State',
						margin : '5 0 0 0',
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
					// allowBlank : false
					}, {
						xtype : 'checkbox',
						inputValue : 1,
						uncheckedValue : 0,
						margin : '5 0 0 0',
						fieldLabel : 'Is Billing Tax',
						name : 'isBillingTax'
					}]
				}]
			}]

		},

		{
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
	}

	]

});
