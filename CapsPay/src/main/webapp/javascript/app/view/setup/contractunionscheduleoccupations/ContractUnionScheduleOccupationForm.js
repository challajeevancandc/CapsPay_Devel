/**
 * Admin's setup - Contract Union Schedule Occupation form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractunionscheduleoccupations.ContractUnionScheduleOccupationForm',
				{
					extend : 'CapsPay.view.common.CustomForm',
					requires : [ 'CapsPay.view.common.CustomForm' ],
					xtype : 'setup-contractunionscheduleoccupationform',
					isDuplicateBtn : false,
					autoScroll : true,
					bodyPadding : 10,
					defaults : {
						xtype : 'customtextfield',
						layout : 'anchor'
					},
					items : [
					/* hidden field is used to save/update/delete the form */
					{
						fieldLabel : 'IdScheduleOccupation',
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
						anchor : '100%',
						layout : 'hbox',
						defaults : {
							labelWidth : 150,
							width : '50%'
						},
						items : [ {
							xtype : 'fieldcontainer',
							maxWidth : 300,
							layout : {
								type : 'hbox',
								pack : 'start',
								align : 'stretch'
							},
							items : [ {
								xtype : 'customtextfield',
								allowBlank : false,
								flex : 1
							}, {
								xtype : 'button',
								width : 20,
								iconCls : 'magnifier-icon',
								listeners : {
									click : 'openCostCodeSearchWin'
								}
							} ],
							fieldLabel : 'Occ Code',
							name : 'vendorNumber'
						},

						{
							xtype : 'customtextfield',
							fieldLabel : 'Union Occupation Code',
							maxLength : 20,
							maxWidth : 250,
							margin : '0 0 0 20',
							allowBlank : false,
							name : 'unionOccupationCode'
						} ]
					}, {
						xtype : 'customtextarea',
						anchor : '100%',
						fieldLabel : 'Description',
						allowBlank : false,
						labelWidth : 150,
						maxWidth : 570,
						maxLength : 255,
						name : 'description'
					}, {
						xtype : 'container',
						anchor : '100%',
						layout : 'hbox',
						defaults : {
							labelWidth : 150,
							width : '50%'
						},
						items : [ {
							// columnWidth:0.5,
							maxWidth : 300,
							xtype : 'container',
							defaults : {
								labelWidth : 150,
								width : '100%'
							},
							items : [ {
								xtype : 'numberfield',
								fieldLabel : 'Guarantee Days',
								minValue : 0,
								maxLength : 4,
								allowDecimals : false,
								hideTrigger : true,
								keyNavEnabled : false,
								mouseWheelEnabled : false,
								maxWidth : 220,
								allowBlank : false,
								name : 'gtyDays'
							}, {
								xtype : 'numberfield',
								fieldLabel : 'Distant Guarantee Days',
								minValue : 0,
								maxLength : 4,
								allowDecimals : false,
								hideTrigger : true,
								keyNavEnabled : false,
								mouseWheelEnabled : false,
								maxWidth : 220,
								allowBlank : false,
								name : 'distGtyDays'
							}, {
								xtype : 'combo',
								fieldLabel : 'W/Comp Type',
								maxWidth : 300,
								valueField : 'id',
								displayField : 'value',
								queryMode : 'local',
								forceSelection : true,
								allowBlank : false,
								bind : {
									store : '{setupWCompTypeList}'
								},
								name : 'wcompCode'
							}, {
								xtype : 'customtextfield',
								fieldLabel : 'Am Performance Type',
								maxWidth : 300,
								maxLength : 20,
								name : 'amOccCode'
							}, {
								xtype : 'checkbox',
								fieldLabel : 'Is Active',
								maxWidth : 400,
								name : 'isActive'
							} ]
						}, {
							columnWidth : 0.5,
							xtype : 'container',
							margin : '0 0 0 20',
							defaults : {
								labelWidth : 150,
								width : '100%'
							},
							items : [ {
								xtype : 'customnumberfield',
								fieldLabel : 'Guarantee Hours',
								decimalPrecision : 2,
								minValue : 0,
								maxLength : 9,
								name : 'gtyHours',
								maxWidth : 250
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Distant Guarantee Hours',
								decimalPrecision : 2,
								minValue : 0,
								maxLength : 9,
								name : 'distGtyHours',
								maxWidth : 250
							}, {
								xtype : 'checkbox',
								fieldLabel : 'Allowed For Corp',
								inputValue : 1,
								uncheckedValue : 0,
								name : 'isAllowedForCorp',
								maxWidth : 300
							}, {
								xtype : 'checkbox',
								fieldLabel : 'Calc Prod Fee',
								inputValue : 1,
								uncheckedValue : 0,
								name : 'isCalcProdFee',
								maxWidth : 300
							}, {
								xtype : 'checkbox',
								fieldLabel : 'Is Talent',
								inputValue : 1,
								uncheckedValue : 0,
								name : 'isTalent',
								maxWidth : 300
							} ]
						} ]
					}, {
						xtype : 'container',
						layout : 'hbox',
						padding : '5 5 0 0',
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
					} ]
				});