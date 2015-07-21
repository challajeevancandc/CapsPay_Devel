/**
 * This is contract union deduction form view
 * 
 * @author kshahu
 */

Ext.define(	'CapsPay.view.setup.contractuniondeductions.ContractUnionDeductionForm',
				{
					extend : 'CapsPay.view.common.CustomForm',
					requires : [ 'CapsPay.view.common.CustomForm',
							'CapsPay.view.common.CustomCombo' ],
					xtype : 'setup-contractuniondeductionform',
					isDuplicateBtn : false,
					autoScroll : true,
					bodyPadding : 10,
					layout : 'anchor',
					defaults : {
						xtype : 'customtextfield',
						anchor : '100%',
						labelWidth : 150
					},
					items : [
					/* hidden field is used to save/update/delete the form */
					{
						fieldLabel : '',
						hidden : true,
						name : 'id'
					}, {
						fieldLabel : 'UpdateCount',
						hidden : true,
						name : 'updateCount'
					},
					/* end hidden field */

					{
						xtype : 'fieldcontainer',
						layout : 'column',
						defaults:{
							maxWidth:300
						},
						items : [ {
							columnWidth : .3,
							xtype : 'container',
							defaults : {
								labelWidth : 150,
								maxWidth : 300
							},
							layout : {
								type : 'vbox',
								align : 'stretch',
								pack : 'start'
							},
							items : [ {
								xtype : 'combo',
								fieldLabel : 'Deduction Type',
								/*
								 * bind : { store : '{unionLocalsList}' },
								 */
								valueField : 'id',
								displayField : 'value',
								queryMode : 'local',
								name : 'deductionType'
							}, {
								xtype : 'datefield',
								fieldLabel : 'Effective Date',
								name : 'effectiveDate'
							}, {
								xtype : 'checkbox',
								fieldLabel : 'Is Active',
								name : 'isActive'
							}, {
								xtype : 'combo',
								fieldLabel : 'Calculate On',
								bind : {
									store : '{calculateOnList}'
								},
								valueField : 'calculateOnValue',
								displayField : 'calculateOnDescription',
								queryMode : 'local',
								forceSelection : true,
								name : 'calculateOn'
							}, {
								xtype : 'combo',
								fieldLabel : 'When to deduct',
								bind : {
									store : '{DeductionPayList}'
								},
								valueField : 'deductPayValue',
								displayField : 'deductPayDescription',
								queryMode : 'local',
								forceSelection : true,
								name : 'whenToDeduct'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Cap Lifetime Amount',
								maxLength : 9,
								decimalPrecision : 2,
								name : 'capLifeTimeAmount'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Cap Month Amount',
								maxLength : 9,
								decimalPrecision : 2,
								name : 'capMonthAmount'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Employer Match Amount',
								maxLength : 9,
								decimalPrecision : 2,
								name : 'employerMatchAmount'
							}, {
								xtype : 'textfield',
								fieldLabel : 'Bank Account',
								name : 'bankAccount'
							}, {
								xtype : 'fieldcontainer',
								fieldLabel : 'Vendor Number',
								layout : {
									type : 'hbox',
									pack : 'start',
									align : 'stretch'
								},
								items : [ {
									xtype : 'textfield',
									name : 'vendorNumber',
									flex : 1
								}, {
									xtype : 'button',
									width : 20,
									iconCls : 'magnifier-icon',
									listeners : {
										click : 'openVendorSearchWin'
									}
								} ]

							} ]
						}, {
							columnWidth : .3,
							xtype : 'container',
							layout : {
								type : 'anchor',
								// align:'stretch',
								pack : 'start'
							},
							margin : '0 0 0 20',
							defaults : {
								labelWidth : 150,
								maxWidth : 300,
								anchor : '100%'
							},
							items : [ {
								xtype : 'displayfield',
								fieldLabel : 'Description',
								name : 'description'
							}, {
								xtype : 'numberfield',
								fieldLabel : 'Priority',
								name : 'priority',
								minValue : 0,
								allowDecimals : false,
								hideTrigger : true,
								keyNavEnabled : false,
								mouseWheelEnabled : false
							}, {
								xtype : 'combo',
								fieldLabel : 'Inactive Reason',
								listConfig : {
									minWidth : 300
								},
								/*
								 * bind : { store : '{contractList}' },
								 */
								valueField : 'id',
								displayField : 'value',
								queryMode : 'local',
								name : 'inactiveReason'
							}, {
								xtype : 'combo',
								fieldLabel : 'Calculate By',
								bind : {
									store : '{calculateByList}'
								},
								valueField : 'calculateByValue',
								displayField : 'calculateByDescription',
								queryMode : 'local',
								forceSelection : true,
								name : 'calculateBy'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Net Check Minimum',
								maxLength : 9,
								decimalPrecision : 2,
								name : 'netCheckMinimum'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Cap YTD Amount',
								maxLength : 9,
								decimalPrecision : 2,
								name : 'capYTDAmount'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Cap Check Amount',
								maxLength : 9,
								decimalPrecision : 2,
								name : 'capCheckAmount'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Employer Match Percent',
								decimalPrecision : 4,
								name : 'employerMatchPercent'
							}, {
								xtype : 'textfield',
								fieldLabel : 'Bank Route',
								name : 'bankRoute'
							}, {
								xtype : 'textfield',
								fieldLabel : 'Vendor Name',
								name : 'vendorName'
							} ]
						}, {
							columnWidth : .4,
							xtype : 'container',
							layout : {
								type : 'anchor',
								// align:'stretch',
								pack : 'start'
							},
							margin : '0 0 0 20',
							defaults : {
								labelWidth : 180,
								maxWidth : 300,
								anchor : '100%'
							},
							items : [ {
								xtype : 'displayfield',
								fieldLabel : ''
							}, {
								xtype : 'displayfield',
								fieldLabel : ''
							}, {
								xtype : 'checkbox',
								fieldLabel : 'Reduce Pensionable Wages',
								name : 'reducePensionableWages'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Amount/Percentage',
								decimalPrecision : 4,
								name : 'amountPercentage'
							}, {
								xtype : 'checkbox',
								fieldLabel : 'Zero Net Check',
								name : 'zeroNetCheck'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Cap YTD Catch-up Amount',
								decimalPrecision : 2,
								name : 'capYTDCatchupAmount'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Cap Work Period Amount',
								decimalPrecision : 2,
								name : 'capWorkPeriodAmount'
							}, {
								xtype : 'checkbox',
								fieldLabel : 'Exclude Vac Pay',
								name : 'excludeVacPay'
							}, {
								xtype : 'checkbox',
								fieldLabel : 'Exclude Hol Pay',
								name : 'excludeHolPay'
							} ]
						} ]
					},

					{
						xtype : 'container',
						layout : 'hbox',
						items : [ {
							xtype : 'displayfield',
							fieldLabel : 'Last updated By'
						}, {
							xtype : 'tbspacer',
							width : 5
						}, {
							xtype : 'displayfield',
							name : 'updateUser'
						}, {
							xtype : 'tbspacer',
							width : 50
						}, {
							xtype : 'label',
							text : ' @ '
						}, {
							xtype : 'tbspacer',
							width : 5
						}, {
							xtype : 'displayfield',
							fieldLabel : '',
							name : 'updateDatetime'
						} ]
					}

					]
				});