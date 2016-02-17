/**
 * Main's eor - Eor Employee -> Deductions view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeData',{
	extend : 'Ext.container.Container',
	requires : [ 'Ext.container.Container',
			'Ext.grid.filters.Filters' ],
	xtype : 'eoremployee-data',
	// added property to get the grid object and form
	// dynamically
//	gridReference : 'eoremployeedataGrid',
//	formReference : 'eoremployeedataForm',
	bodyPadding : '10 10 20 10',
	autoScroll : true,
	// End
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'form',
		border : false,
		reference : 'eorEmployeeDataForm',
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
		items : [
				{
					xtype : 'form',
					border : false,
					reference : 'eorEmployeeDataDetails',
					items : [ {
						xtype : 'container',
						layout : {
							type : 'column',
							pack : 'start'
						},
						items : [
								{
									xtype : 'container',
									layout : 'vbox',
									defaults : {
										labelWidth : 100,
										labelSeparator : ''
									},
									items : [
									        {
									        	xtype : 'hiddenfield',
									        	name : 'eorEmployeeId'
									        },
									        {
									        	xtype : 'hiddenfield',
									        	name : 'updateCount'
									        },
											{
												xtype : 'textfield',
												fieldLabel : 'SSN',
												maxWidth : 210,
												allowBlank : false,
												plugins : [ new CapsPay.util.InputTextMask('999-99-9999') ],
												reference : 'txtEmployeeDataSSN',
												name : 'ssn'
											},
											{
												xtype : 'customtextfield',
												fieldLabel : 'Last Name',
												maxWidth : 320,
												maxLength : 45,
												vtype : 'name',
												allowBlank : false,
												name : 'lastName'
											},
											{
												xtype : 'combo',
												selectOnFocus : true,
												fieldLabel : 'Gender',
												forceSelection : true,
												maxWidth : 210,
												bind : {
													store : '{employeeGenderList}'
												},
												valueField : 'genderId',
												displayField : 'genderName',
												queryMode : 'local',
												allowBlank : false,
												name : 'gender'
											},
											{
												xtype : 'datefield',
												fieldLabel : 'Birth Date',
												maxWidth : 210,
												allowBlank : false,
												format : Helper.getDefaultDateFormat(),
												maxValue : new Date(),
												itemId : 'birthDate',
												endDateField : 'eorHireDate',
												vtype : 'daterange',
												reference : 'dtEmployeeBirthDate',
												name : 'birthDate',
												listeners : {
													select : 'onBirthDateSelect'
												}
											},
											{
												xtype : 'textfield',
												fieldLabel : 'Email',
												maxWidth : 320,
												vtype : 'email',
												name : 'email'
											},
											{
												xtype : 'container',
												layout : 'hbox',
												anchor : '100%',
												defaults : {
													labelSeparator : '',
													labelWidth : 100
												},
												items : [
														{
															xtype : 'checkbox',
															fieldLabel : 'Pay to Agent',
															inputValue : 1,
															uncheckedValue : 0,
															reference : 'cbPayToAgent',
															name : 'isPayToAgent'
														},
														{
															xtype : 'textfield',
															fieldLabel : 'Agent Number',
															labelWidth : 90,
															margin : '0 0 0 20',
															maxWidth : 150,
															bind : {
																disabled : '{!cbPayToAgent.checked}'
															},
															reference : 'nfAgentNumber',
															name : 'agentNum'
														},
														{
															xtype : 'button',
															iconCls : 'magnifier-icon',
															margin : '0 0 0 5',
															tooltip : 'Find Agent',
															bind : {
																disabled : '{!cbPayToAgent.checked}'
															},
															listeners : {
																click : 'onFindAgentBtnClick'
															}
														} ]
											},
											{

												xtype : 'combo',
												selectOnFocus : true,
												fieldLabel : 'Pay Frequency',
												margin : '10 0 0 0',
												forceSelection : true,
												maxWidth : 210,
												valueField : 'payFrequencyId',
												displayField : 'payFrequencyValue',
												value : 'W',
												queryMode : 'local',
												allowBlank : false,
												bind : {
													store : '{garnishmentPayCycleList}'
												},
												name : 'payFrequency'
											},
											{
												xtype : 'customtextfield',
												fieldLabel : 'Home Venue',
												margin : '5 0 0 0',
												maxWidth : 320,
												name : 'homeVenue'
											},
											{
												xtype : 'combo',
												selectOnFocus : true,
												fieldLabel : 'Client',
												margin : '5 0 0 0',
												forceSelection : true,
												maxWidth : 320,
												bind : {
													store : '{eorEmployeeClientRehireComboList}'
												},
												listConfig : {
													minWidth : 400
												},
												valueField : 'clientId',
												displayField : 'clientName',
												queryMode : 'local',
												reference : 'clientRehireCombo',
												name : 'clientId',
												listeners : {
													select : 'onClientRehireSelect'
												}
											},
											{
												xtype : 'displayfield',
												margin : '5 0 0 0',
												fieldLabel : 'Update Userid',
												name : 'userId'
											} ]
								},
								{
									xtype : 'container',
									margin : '0 0 0 10',
									layout : 'vbox',
									defaults : {
										labelWidth : 100,
										labelSeparator : ''
									},
									items : [
											{
												xtype : 'combo',
												selectOnFocus : true,
												fieldLabel : 'Status',
												forceSelection : true,
												maxWidth : 210,
												bind : {
													store : '{employeeStatusList}'
												},
												valueField : 'statusId',
												displayField : 'statusDescription',
												value : 'A',
												queryMode : 'local',
												allowBlank : false,
												reference : 'cmbEmployeeStatus',
												name : 'employeeStatus',
												listeners : {
													select : 'onEmployeeStatusComboSelect'
												}
											},
											{
												xtype : 'customtextfield',
												fieldLabel : 'First Name',
												maxWidth : 320,
												maxLength : 45,
												vtype : 'name',
												allowBlank : false,
												name : 'firstName'
											},
											{
												xtype : 'combo',
												selectOnFocus : true,
												fieldLabel : 'Citizen Status',
												forceSelection : true,
												maxWidth : 210,
												bind : {
													store : '{employeeCitizenStatusList}'
												},
												valueField : 'citizenId',
												displayField : 'citizenDes',
												queryMode : 'local',
												allowBlank : false,
												reference : 'cmbEmployeeCitizen',
												name : 'citizenStatus'
											},
											{
												xtype : 'datefield',
												fieldLabel : 'EOR Hire Date',
												maxWidth : 210,
												allowBlank : false,
												format : Helper.getDefaultDateFormat(),
												maxValue : new Date(),
												itemId : 'eorHireDate',
												vtype : 'daterange',
												startDateField : 'birthDate',
												endDateField : 'rehireDate',
												reference : 'dtEorHireDate',
												name : 'eorHireDate'
											},
											{
												xtype : 'textfield',
												fieldLabel : 'Phone 1',
												maxWidth : 210,
												plugins : [ new CapsPay.util.InputTextMask('999-999-9999') ],
												name : 'phone1'
											},
											{
												xtype : 'displayfield',
												fieldLabel : 'Agent Name',
												name : 'agentName'
											},
											{
												xtype : 'checkbox',
												fieldLabel : 'Expenses on Separate Check',
												labelWidth : 190,
												inputValue : 1,
												uncheckedValue : 0,
												name : 'isExpenseOnSepCheck'
											},
											{
												xtype : 'customtextfield',
												fieldLabel : 'Home Division',
												maxWidth : 320,
												name : 'homeDivision'
											},
											{
												xtype : 'datefield',
												fieldLabel : 'Client Hire Date',
												maxWidth : 210,
												format : Helper.getDefaultDateFormat(),
												reference : 'dfClientHireDate',
												name : 'clientHireDate'
											},
											{
												xtype : 'displayfield',
												fieldLabel : 'Update Date',
												maxWidth : 320,
												name : 'updateDatetime'
											} ]
								},
								{
									xtype : 'container',
									margin : '0 0 0 10',
									layout : 'vbox',
									defaults : {
										labelWidth : 120,
										labelSeparator : ''
									},
									items : [
											{
												xtype : 'datefield',
												fieldLabel : 'Term Date',
												maxWidth : 230,
												reference : 'dtTermDate',
												name : 'termDate'
											},
											{
												xtype : 'customtextfield',
												fieldLabel : 'MI',
												labelAlign : 'right',
												maxWidth : 150,
												maxLength : 2,
												name : 'middleInitial'
											}, 
											/*{
												xtype : 'container',
												layout : 'hbox',
												anchor : '100%',
												defaults : {
													labelSeparator : '',
													labelWidth : 120
												},
												items : [
														{
															xtype : 'checkbox',
															fieldLabel : 'CFWT Exempt',
															maxWidth : 120,
															inputValue : 1,
															uncheckedValue : 0,
															disabled : true,
															name : 'isCFWTExempt'
														},
														{
															xtype : 'customtextfield',
															fieldLabel : 'MI',
															margin : '0 0 0 20',
															labelWidth : 20,
															maxWidth : 60,
															maxLength : 2,
															name : 'middleInitial'
														} ]
											},*/
											{
												xtype : 'container',
												layout : 'hbox',
												anchor : '100%',
												defaults : {
													labelSeparator : '',
													labelWidth : 120
												},
												items : [
														{
															xtype : 'combo',
															selectOnFocus : true,
															fieldLabel : 'Employee Type',
															forceSelection : true,
															margin : '5 0 0 0',
															maxWidth : 320,
															bind : {
																store : '{employeeTypeComboList}'
															},
															listConfig : {
																minWidth : 500
															},
															valueField : 'employeeTypeId',
															displayField : 'employeeTypeDescription',
															queryMode : 'local',
															allowBlank : false,
															reference : 'cmbEorDataEmployeeType',
															name : 'employeeTypeId',
															listeners : {
																select : 'onEmployeeTypeComboSelect'
															}
														},
														{
															xtype : 'datefield',
															fieldLabel : 'NRA Expiry Date',
															margin : '0 0 0 20',
															labelWidth : 100,
															maxWidth : 210,
															hidden : true,
															reference : 'dfNraExpiryDate',
															name : 'nraExpiryDate'
														} ]
											},
											{
												xtype : 'combo',
												selectOnFocus : true,
												fieldLabel : 'Ethnicity',
												forceSelection : true,
												margin : '5 0 0 0',
												maxWidth : 320,
												bind : {
													store : '{employeeEthnicityList}'
												},
												valueField : 'idEthnicity',
												displayField : 'valueEthnicity',
												queryMode : 'local',
												name : 'ethnicity'
											},
											{
												xtype : 'textfield',
												fieldLabel : 'Phone 2',
												maxWidth : 230,
												margin : '5 0 0 0',
												plugins : [ new CapsPay.util.InputTextMask('999-999-9999') ],
												name : 'phone2'
											},
											{
												xtype : 'customtextfield',
												fieldLabel : 'Warning',
												margin : '5 0 0 0',
												maxWidth : 320,
												name : 'warningMessage'
											},
											{
												xtype : 'customtextfield',
												fieldLabel : 'Check Memo',
												margin : '5 0 0 0',
												maxWidth : 320,
												name : 'checkMemo'
											},
											{
												xtype : 'customtextfield',
												fieldLabel : 'Home Department',
												margin : '5 0 0 0',
												maxWidth : 320,
												name : 'homeDepartment'
											},
											{
												xtype : 'datefield',
												fieldLabel : 'Rehire Date',
												margin : '5 0 0 0',
												maxWidth : 230,
												itemId : 'rehireDate',
												vtype : 'daterange',
												startDateField : 'eorHireDate',
												reference : 'dtRehireDate',
												name : 'rehireDate'
											} ]
								} ]
					} ]
				},

				// Permanent Address
				{
					xtype : 'form',
					border : false,
					reference : 'eorEmployeeDataPR',
					items : [ {
						xtype : 'panel',
						title : 'Permanent Address',
						tools : [ {
							type : 'restore',
							callback : function() {
								// show help here
							}
						} ],
						items : [ {
							xtype : 'container',
							margin : '5 0 0 0',
							layout : {
								type : 'column',
								pack : 'start'
							},
							items : [
									{
										xtype : 'container',
										layout : 'vbox',
										defaults : {
											labelWidth : 100,
											labelSeparator : ''
										},
										items : [
										        {
										        	xtype : 'hiddenfield',
										        	name : 'pEorEmployeeAddressId'
										        },
												{
													xtype : 'customtextfield',
													fieldLabel : 'Address 1',
													maxWidth : 320,
													name : 'pAddressLine1'
												},
												{
													xtype : 'customtextfield',
													fieldLabel : 'City',
													maxWidth : 320,
													name : 'pCity'
												},
												{
													xtype : 'customtextfield',
													fieldLabel : 'Zip',
													maxWidth : 320,
													name : 'pZip'
												},
												{
													xtype : 'displayfield',
													fieldLabel : 'Update Userid',
													name : 'pUserId'
												} ]
									},
									{
										xtype : 'container',
										margin : '0 0 0 10',
										layout : 'vbox',
										defaults : {
											labelWidth : 100,
											labelSeparator : ''
										},
										items : [
												{
													xtype : 'customtextfield',
													fieldLabel : 'Address 2',
													maxWidth : 320,
													name : 'pAddressLine2'
												},
												{
													xtype : 'container',
													layout : 'hbox',
													anchor : '100%',
													defaults : {
														labelSeparator : '',
														labelWidth : 100
													},
													items : [
															{
																xtype : 'combo',
																selectOnFocus : true,
																fieldLabel : 'State',
																forceSelection : true,
																maxWidth : 160,
																bind : {
																	store : '{stateComboList}'
																},
																listConfig : {
																	minWidth : 300
																},
																valueField : 'state',
																displayField : 'state',
																tpl: Ext.create('Ext.XTemplate',
														                  '<tpl for=".">',
														                   '<div class="x-boundlist-item">',
														                     '{state} - {name}',
														                   '</div>',
														                  '</tpl>'
																),
																queryMode : 'local',
																reference : 'stateCombo',
																name : 'pState'
															},
															{
																xtype : 'combo',
																selectOnFocus : true,
																fieldLabel : 'Country',
																margin : '0 0 0 10',
																labelWidth : 60,
																forceSelection : true,
																maxWidth : 210,
																bind : {
																	store : '{countryList}'
																},
																valueField : 'iso',
																displayField : 'name',
																value : 'US',
																queryMode : 'local',
																name : 'pCountry',
																listeners : {
																	select : 'onCountryComboSelect'
																}
															} ]
												},
												{
													xtype : 'displayfield',
													fieldLabel : 'Address Geocode',
													margin : '5 0 0 0',
													maxWidth : 320,
													name : 'pAddressGeocode'
												},
												{
													xtype : 'displayfield',
													fieldLabel : 'Update Date',
													maxWidth : 320,
													name : 'pUpdateDatetime'
												} ]
									} ]
						} ]
					} ]
				},
				{
					xtype : 'tbspacer',
					height : 1
				},

				// Mailing Address
				{
					xtype : 'form',
					border : false,
					reference : 'eorEmployeeDataMailing',
					items : [ {
						xtype : 'panel',
						title : 'Mailing Address',
						useArrows : true,
						collapsible : true,
						collapsed : true,
						tools : [ {
							type : 'restore',
							callback : function() {
								// show help here
							}
						} ],
						items : [ {
							xtype : 'container',
							margin : '5 0 0 0',
							layout : {
								type : 'column',
								pack : 'start'
							},
							items : [
									{
										xtype : 'container',
										layout : 'vbox',
										defaults : {
											labelWidth : 100,
											labelSeparator : ''
										},
										items : [
												{
													xtype : 'hiddenfield',
													name : 'mailingEorEmployeeAddressId'
												},
												{
													xtype : 'customtextfield',
													fieldLabel : 'Address 1',
													maxWidth : 320,
													name : 'mailingAddressLine1'
												},
												{
													xtype : 'customtextfield',
													fieldLabel : 'City',
													maxWidth : 320,
													name : 'mailingCity'
												},
												{
													xtype : 'customtextfield',
													fieldLabel : 'Zip',
													maxWidth : 320,
													name : 'mailingZip'
												},
												{
													xtype : 'displayfield',
													fieldLabel : 'Update Userid',
													name : 'mailingUserId'
												} ]
									},
									{
										xtype : 'container',
										margin : '0 0 0 10',
										layout : 'vbox',
										defaults : {
											labelWidth : 100,
											labelSeparator : ''
										},
										items : [
												{
													xtype : 'customtextfield',
													fieldLabel : 'Address 2',
													maxWidth : 320,
													name : 'mailingAddressLine2'
												},
												{
													xtype : 'container',
													layout : 'hbox',
													anchor : '100%',
													defaults : {
														labelSeparator : '',
														labelWidth : 100
													},
													items : [
															{
																xtype : 'combo',
																selectOnFocus : true,
																fieldLabel : 'State',
																forceSelection : true,
																maxWidth : 160,
																bind : {
																	store : '{stateComboMailingList}'
																},
																listConfig : {
																	minWidth : 300
																},
																valueField : 'state',
																displayField : 'state',
																tpl: Ext.create('Ext.XTemplate',
														                  '<tpl for=".">',
														                   '<div class="x-boundlist-item">',
														                     '{state} - {name}',
														                   '</div>',
														                  '</tpl>'
																),
																queryMode : 'local',
																reference : 'stateComboMailing',
																name : 'mailingState'
															},
															{
																xtype : 'combo',
																selectOnFocus : true,
																fieldLabel : 'Country',
																margin : '0 0 0 10',
																labelWidth : 60,
																forceSelection : true,
																maxWidth : 210,
																bind : {
																	store : '{countryList}'
																},
																valueField : 'iso',
																displayField : 'name',
																value : 'US',
																queryMode : 'local',
																name : 'mailingCountry',
																listeners : {
																	select : 'onCountryComboMailingSelect'
																}
															} ]
												},
												{
													xtype : 'displayfield',
													fieldLabel : 'Address Geocode',
													margin : '5 0 0 0',
													maxWidth : 320,
													name : 'mailingAddressGeocode'
												},
												{
													xtype : 'checkbox',
													inputValue : 1,
													uncheckedValue : 0,
													margin : '0 0 0 10',
													name : 'mailingIsMailingActive',
													boxLabel : 'Is Active'
												},
												{
													xtype : 'displayfield',
													fieldLabel : 'Update Date',
													maxWidth : 320,
													name : 'mailingUpdateDatetime'
												} ]
									} ]
						} ]
					} ]
				},
				{
					xtype : 'tbspacer',
					height : 1
				},
				// W4 Federal Data
				{
					xtype : 'form',
					border : false,
					reference : 'eorEmployeeDataFederal',
					items : [ {
						xtype : 'panel',
						title : 'W4 Federal data',
						reference : 'feldsetW4Federal',
						items : [ {
							xtype : 'container',
							margin : '5 0 0 0',
							layout : {
								type : 'column',
								pack : 'start'
							},
							items : [
									{
										xtype : 'container',
										layout : 'vbox',
										defaults : {
											labelWidth : 100,
											labelSeparator : ''
										},
										items : [
										        {
										        	xtype : 'hiddenfield',
										        	name : 'eorEmployeeW4FedId'
										        },
												{
													xtype : 'combo',
													selectOnFocus : true,
													fieldLabel : 'Filing Status',
													forceSelection : true,
													maxWidth : 320,
													bind : {
														store : '{filingStatusList}',
														disabled : '{rfLookIRSStatus.checked}'
													},
													valueField : 'filingStatus',
													displayField : 'filingStatusDesc',
													value : '1',
													queryMode : 'local',
													name : 'filingStatus',
													reference : 'cmbFilingStatus',
													listeners : {
														select : 'onFilingComboSelect'
													}
												},
												{
													xtype : 'customnumberfield',
													fieldLabel : 'Additional Wh',
													maxWidth : 210,
													reference : 'nfAdditionalWh',
													name : 'additionalWh'
												},
												{
													xtype : 'checkbox',
													fieldLabel : 'Sui Res State',
													inputValue : 1,
													uncheckedValue : 0,
													reference : 'cbSuiResState',
													name : 'isSuiResState'
												},
												{
													xtype : 'displayfield',
													fieldLabel : 'Effective Date',
													value : Ext.util.Format.date(new Date(), 'm/d/Y'),
													// format : Helper.getDefaultDateFormat(),
													maxWidth : 320,
													name : 'effectiveDate'
												} ]
									},
									{
										xtype : 'container',
										margin : '0 0 0 10',
										layout : 'vbox',
										defaults : {
											labelWidth : 100,
											labelSeparator : ''
										},
										items : [
												{
													xtype : 'numberfield',
													fieldLabel : 'Num Allowances',
													hideTrigger : true,
													keyNavEnabled : false,
													mouseWheelEnabled : false,
													maxWidth : 210,
													disabled : true,
													value : '0',
													reference : 'nfNumAllowances',
													name : 'numAllowances'
												},
												{
													xtype : 'checkbox',
													fieldLabel : 'Fwt Exempt',
													inputValue : 1,
													uncheckedValue : 0,
													reference : 'cbFwtExempt',
													name : 'isFwtExempt'
												},
												{
													xtype : 'checkbox',
													fieldLabel : 'Specify Sui State',
													inputValue : 1,
													uncheckedValue : 0,
													reference : 'cbSpecifySuiState',
													name : 'isSpecifySuiState'
												},
												{
													xtype : 'displayfield',
													fieldLabel : 'Update UserId',
													maxWidth : 320,
													name : 'w4FedUserId'
												} ]
									},
									{
										xtype : 'container',
										margin : '0 0 0 10',
										layout : 'vbox',
										defaults : {
											labelWidth : 100,
											labelSeparator : ''
										},
										items : [
												{
													xtype : 'checkbox',
													fieldLabel : 'Look IRS Status',
													inputValue : 1,
													uncheckedValue : 0,
													reference : 'rfLookIRSStatus',
													name : 'isIrsStatusLock'
												},
												{
													xtype : 'datefield',
													fieldLabel : 'Exempt Expiry',
													maxWidth : 210,
													reference : 'dtExemptExpiry',
													name : 'exemptExpiry'
												},
												{
													xtype : 'combo',
													selectOnFocus : true,
													fieldLabel : 'Sui State',
													valueField : 'state',
													displayField : 'name',
													queryMode : 'local',
													forceSelection : true,
													maxWidth : 210,
													bind : {
														store : '{stateList}'
													},
													listConfig : {
														minWidth : 200
													},
													reference : 'cmbSuiState',
													name : 'suiState'
												},
												{
													xtype : 'displayfield',
													fieldLabel : 'Update Date',
													maxWidth : 320,
													name : 'w4FedUpdateDatetime'
												} ]
									} ]
						} ]
					} ]
				},
				{
					xtype : 'tbspacer',
					height : 1
				},
				{
					xtype : 'form',
					border : false,
					reference : 'eorEmployeeDataNotes',
					items : [ {
						xtype : 'panel',
						title : 'Notes',
						layout : {
							type : 'vbox',
							pack : 'start'
						},
						items : [
								{
									xtype : 'grid',
									margin : '10 0 0 5',
									width : '85%',
									height : 100,
									border : true,
									autoScroll : true,
									columns : [ {
										text : 'Comment',
										dataIndex : 'comment',
										flex : 1,
										minWidth : 350
									}, {
										text : 'By',
										dataIndex : 'by',
										minWidth : 120
									}, {
										text : 'Date',
										dataIndex : 'date',
										minWidth : 120
									} ],
									bind : {
										store : '{commentEmployeeDataList}'
									},
									flex : 1,
									split : true
								},
								{
									xtype : 'fieldcontainer',
									margin : '5 0 0 30',
									layout : {
										type : 'hbox',
										pack : 'center'
									},
									items : [
											{
												xtype : 'button',
												text : 'Add / Update',
												handler : 'onAddUpdateBtnClick'// onSaveBtnClick
											},
											{
												xtype : 'button',
												text : 'Clear',
												margin : '0 0 0 10',
												handler : 'onClearBtnClick'
											},
											{
												xtype : 'button',
												text : 'Delete',
												margin : '0 0 0 10',
												handler : 'onDeleteBtnClick'
											} ]
								},
								{
									xtype : 'customtextarea',
									fieldLabel : 'Note',
									labelAlign : 'top',
									margin : '5 0 0 5',
									width : '60%',
									height : '20',
									name : 'note'
								},
								{
									xtype : 'container',
									layout : 'hbox',
									padding : '5 5 0 5',
									items : [
											{
												xtype : 'displayfield',
												fieldLabel : 'Updated Userid',
												name : 'updateUser'
											},
											{
												xtype : 'tbspacer',
												width : 90
											},
											{
												xtype : 'displayfield',
												fieldLabel : 'Update Date',
												name : 'updateDatetime'
											} ]
								} ]
					} ]
				} ]
	}
	]
});