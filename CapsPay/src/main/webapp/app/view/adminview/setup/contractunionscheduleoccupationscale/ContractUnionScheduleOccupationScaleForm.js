/**
 * Admin's setup - Contract Union Schedule Occupation Scale form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionscheduleoccupationscale.ContractUnionScheduleOccupationScaleForm',
				{
					extend : 'CapsPay.view.common.CustomForm',
					requires : [ 'CapsPay.view.common.CustomForm' ],
					xtype : 'setup-contractunionscheduleoccupationscaleform',
					isDuplicateBtn : false,
					isImportBtn : true,
					isExportBtn : true,
					autoScroll : true,
					bodyPadding : '5 0 5 10',
					defaults : {
						xtype : 'customtextfield',
						layout : 'anchor'
					},
					fieldDefaults :{
						labelWidth:150,
						labelSeparator : ''
					},
					items : [
					/* hidden field is used to save/update/delete the form */
					{
						fieldLabel : 'ScheduleOccupationScale Id',
						hidden : true,
						name : 'contractUnionScheduleOccupationScaleId'
					}, {
						fieldLabel : 'UpdateCount',
						hidden : true,
						name : 'updateCount'
					},
					/* end hidden field */

					{
						xtype : 'combo',
						selectOnFocus : true,
						valueField : 'prodValue',
						displayField : 'prodValue',
						queryMode : 'local',
						bind : {
							store : '{prodComboList}'
						},
						fieldLabel : 'Prod',
						forceSelection : true,
						maxWidth : 300,
						labelWidth:150,
						width : '50%',
						name : 'prod'
					}, {
						xtype : 'datefield',
						format : Helper.getDefaultDateFormat(),
						fieldLabel : 'Effective Date',
						maxWidth : 260,
						labelWidth:150,
						width : '50%',
						allowBlank : false,
						name : 'effectiveDate'
					}, {
						xtype : 'container',
						anchor : '100%',
						layout : 'column',
						/*defaults : {
							labelWidth : 150//,
							//width : '100%'
						},*/
						items : [ {
							//columnWidth:0.5,
							maxWidth : 300,
							xtype : 'container',
							defaults : {
								labelWidth : 150,
								maxWidth : 300,
								width : '100%'
							},
							items : [ {
								xtype : 'customnumberfield',
								fieldLabel : 'Scale Rate',
								minValue : 0,
								maxLength : 20,
								allowBlank : false,
								decimalPrecision : 6,
								name : 'scaleRate'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'Rate Units',
								valueField : 'rateUnits',
								displayField : 'rateUnits',
								queryMode : 'local',
								forceSelection : true,
								allowBlank : false,
								bind : {
									store : '{rateUnitList}'
								},
								name : 'rateUnits'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Hourly Scale Rate',
								minValue : 0,
								maxLength : 20,
								allowBlank : false,
								decimalPrecision : 6,
								name : 'hourlyScaleRate'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Hourly Scale OT Rate',
								minValue : 0,
								maxLength : 20,
//								editable : false,
								disabled : true,
								decimalPrecision : 0,
								reference : 'nfHourlyScaleOtRate',
								name : 'hourlyScaleOtRate'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Prod Fee',
								minValue : 0,
								maxLength : 20,
//								editable : false,
								disabled : true,
								decimalPrecision : 0,
								reference : 'nfScaleProdFee',
								name : 'scaleProdFee'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'Prod Fee Units',
								valueField : 'rateUnits',
								displayField : 'rateUnits',
								queryMode : 'local',
								forceSelection : true,
								disabled : true,
								bind : {
									store : '{rateUnitList}'
								},
								reference : 'cmbScaleProdFeeUnits',
								name : 'scaleProdFeeUnits'
							} ]
						}, {
							columnWidth : 1.0,
							xtype : 'container',
							margin : '0 0 0 20',
							defaults : {
								labelWidth : 180,
								maxWidth : 300,
								maxLength : 20,
								minValue : 0,
								width : '100%'
							},
							items : [ {
								xtype : 'customnumberfield',
								fieldLabel : 'Distant Scale Rate',
								width:'100%',
								decimalPrecision : 6,
								name : 'distantScaleRate'
							}, {
								xtype : 'displayfield',
								fieldLabel : 'blank',
								style : 'visibility:hidden'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Distant Hourly Scale Rate',
								decimalPrecision : 6,
								name : 'distantHourlyScaleRate'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Distant Hourly Scale OT Rate',
//								editable : false,
								decimalPrecision : 0,
								disabled : true,
								reference : 'nfDistantHourlyScaleOtRate',
								name : 'distantHourlyScaleOtRate'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Distant Prod Fee',
//								editable : false,
								decimalPrecision : 0,
								disabled : true,
								reference : 'nfDistantScaleProdFee',
								name : 'distantScaleProdFee'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Benefit Hourly Scale Rate',
								decimalPrecision : 6,
								name : 'benefitHourlyScaleRate'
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
						} ]
					} ]
				});