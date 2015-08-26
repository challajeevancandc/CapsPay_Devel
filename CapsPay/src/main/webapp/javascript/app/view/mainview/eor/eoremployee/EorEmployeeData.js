/**
 * Main's eor - Eor Employee -> Deductions view
 * 
 * @author svangara
 */

Ext
		.define(
				'CapsPay.view.mainview.eor.eoremployee.EorEmployeeData',
				{
					extend : 'Ext.container.Container',
					requires : [ 'Ext.container.Container',
							'Ext.grid.filters.Filters' ],
					xtype : 'eoremployee-data',
					// added property to get the grid object and form
					// dynamically
					gridReference : 'eoremployeedataGrid',
					formReference : 'eoremployeedataForm',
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
									xtype : 'fieldcontainer',
									// anchor : '100%',
									layout : {
										type : 'hbox',
										pack : 'start'
									},
									items : [
											{
												xtype : 'fieldcontainer',
												anchor : '100%',
												layout : {
													type : 'vbox',
													pack : 'start'
												},
												defaults : {
													labelWidth : 100,
													labelSeparator : ''
												},
												items : [
														{
															xtype : 'textfield',
															fieldLabel : 'SSN',
															anchor : '20%',
															maxWidth : 200,
															name : 'ssn',
															reference : 'txtEmployeeDataSSN',
															allowBlank : false,
															plugins : [ new CapsPay.util.InputTextMask(
																	'999-99-9999') ]
														},
														{
															xtype : 'customtextfield',
															fieldLabel : 'Last Name',
															anchor : '40%',
															maxWidth : 400,
															vtype : 'name',
															allowBlank : false,
															// margin : '0 0 0
															// 20',
															name : 'lastName'
														},
														{
															xtype : 'combo',
															selectOnFocus : true,
															fieldLabel : 'Gender',
															valueField : 'idGender',
															displayField : 'valueGender',
															queryMode : 'local',
															forceSelection : true,
															allowBlank : false,
															anchor : '20%',
															maxWidth : 200,
															 bind : {
																store : '{employeeGenderList}'
															},
															name : 'gender'
														},
														{
															xtype : 'datefield',
															fieldLabel : 'Birth Date',
															// margin : '0 0 0
															// 10',
															anchor : '23%',
															maxWidth : 230,
															allowBlank : false,
															maxValue: new Date(),
															itemId : 'birthDate',
															endDateField: 'eorHireDate',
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
															// margin : '0 0 0
															// 10',
															anchor : '40%',
															maxWidth : 400,
															vtype : 'email',
															name : 'email'
														},
														{
															xtype : 'fieldcontainer',
															anchor : '100%',
															layout : {
																type : 'hbox',
																pack : 'start'
															},
															defaults : {
																labelWidth : 80,
																labelSeparator : ''
															},
															items : [
																	{
																		xtype : 'checkbox',
																		fieldLabel : 'Pay to Agent',
																		inputValue : 1,
																		uncheckedValue : 0,
																		// margin
																		// : '5
																		// 0 0
																		// 10',
																		reference : 'cbPayToAgent',
																		name : 'paytoAgent'
																	},
																	{
																		xtype : 'numberfield',
																		fieldLabel : 'Agent Number',
																		labelWidth : 90,
																		hideTrigger : true,
																		margin : '0 0 5 0',
																		anchor : '15%',
																		maxWidth : 150,
																		bind : {
																			disabled : '{!cbPayToAgent.checked}'
																		},
																		reference : 'nfAgentNumber',
																		name : 'agentNumber'
																	},
																	{
																		xtype : 'button',
																		iconCls : 'magnifier-icon',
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
															valueField : 'idPay',
															displayField : 'valuePay',
															value : 'W',
															queryMode : 'local',
															forceSelection : true,
															allowBlank : false,
															anchor : '23%',
															maxWidth : 230,
															bind : {
																store : '{garnishmentPayCycleList}'
															},
															name : 'payFrequency'
														},
														{
															xtype : 'customtextfield',
															fieldLabel : 'Home Venue',
															anchor : '40%',
															maxWidth : 400,
															// margin : '0 0 0
															// 20',
															name : 'homeVenue'
														},
														{
															xtype : 'combo',
															selectOnFocus : true,
															fieldLabel : 'Client',
															valueField : 'id',
															displayField : 'value',
															queryMode : 'local',
															forceSelection : true,
															anchor : '40%',
															maxWidth : 400,
															// margin : '0 0 0
															// 20',
															// bind : {
															// store : '{}'
															// },
															name : 'client'
														},
														{
															xtype : 'displayfield',
															fieldLabel : 'Update Userid',
															anchor : '40%',
															maxWidth : 400,
															// margin : '0 0 0
															// 20',
															name : 'updateUser'
														} ]
											},
											{
												xtype : 'fieldcontainer',
												anchor : '100%',
												layout : {
													type : 'vbox',
													pack : 'start'
												},
												defaults : {
													labelWidth : 100,
													labelSeparator : ''
												},
												items : [
														{
															xtype : 'combo',
															selectOnFocus : true,
															fieldLabel : 'Status',
															valueField : 'idStatus',
															displayField : 'valueStatus',
															value : 'A',
															queryMode : 'local',
															forceSelection : true,
															allowBlank : false,
															anchor : '20%',
															maxWidth : 200,
															margin : '0 0 0 10',
															 bind : {
																store : '{employeeStatusList}'
															},
															reference : 'cmbEmployeeStatus',
															name : 'status'
														},
														{
															xtype : 'customtextfield',
															fieldLabel : 'First Name',
															anchor : '40%',
															maxWidth : 400,
															margin : '5 0 0 10',
															vtype : 'name',
															allowBlank : false,
															name : 'firstName'
														},
														{
															xtype : 'combo',
															selectOnFocus : true,
															fieldLabel : 'Citizen Status',
															valueField : 'idCitizen',
															displayField : 'valueCitizen',
															queryMode : 'local',
															forceSelection : true,
															allowBlank : false,
															anchor : '25%',
															maxWidth : 250,
															margin : '5 0 0 10',
															 bind : {
																store : '{employeeCitizenStatusList}'
															},
															reference : 'cmbEmployeeCitizen',
															name : 'citizenStatus'
														},
														{
															xtype : 'datefield',
															fieldLabel : 'EOR Hire Date',
															margin : '5 0 0 10',
															allowBlank : false,
															maxValue: new Date(),
															itemId : 'eorHireDate',
															vtype : 'daterange',
															startDateField: 'birthDate',
															endDateField: 'rehireDate',
															anchor : '25%',
															maxWidth : 250,
															reference : 'dtEorHireDate',
															name : 'eorHireDate'
														},
														{
															xtype : 'textfield',
															reference : 'txtPhone1',
															fieldLabel : 'Phone 1',
															margin : '5 0 0 10',
															anchor : '25%',
															maxWidth : 250,
															name : 'phone1',
															plugins : [ new CapsPay.util.InputTextMask(
																	'999-999-9999') ]
														},
														{
															xtype : 'displayfield',
															fieldLabel : 'Agent Name',
															margin : '5 0 0 10',
															anchor : '30%',
															maxWidth : 300,
															name : 'agentName'
														},
														{
															xtype : 'checkbox',
															fieldLabel : 'Expenses on Separate Check',
															labelWidth : 190,
															inputValue : 1,
															uncheckedValue : 0,
															margin : '5 0 0 10',
															name : 'expensesonSeparateCheck'
														},
														{
															xtype : 'customtextfield',
															fieldLabel : 'Home Division',
															anchor : '40%',
															maxWidth : 400,
															margin : '5 0 0 10',
															name : 'homeDivision'
														},
														{
															xtype : 'datefield',
															fieldLabel : 'Client Hire Date',
															anchor : '40%',
															maxWidth : 400,
//															itemId : 'clientHireDate',
//															vtype : 'daterange',
//															startDateField: 'eorHireDate',
															margin : '5 0 0 10',
															name : 'clientHireDate'
														},
														{
															xtype : 'displayfield',
															fieldLabel : 'Update Date',
															anchor : '40%',
															maxWidth : 400,
															margin : '5 0 0 10',
															name : 'updateDatetime'
														} ]
											},
											{
												xtype : 'fieldcontainer',
												anchor : '100%',
												layout : {
													type : 'vbox',
													pack : 'start'
												},
												defaults : {
													labelWidth : 120,
													labelSeparator : ''
												},
												items : [
														{
															xtype : 'datefield',
															fieldLabel : 'Term Date',
															margin : '0 0 0 10',
															anchor : '25%',
															maxWidth : 250,
															reference : 'dtTermDate',
															name : 'termDate'
														},
														{
															xtype : 'fieldcontainer',
															anchor : '100%',
															layout : {
																type : 'hbox',
																pack : 'start'
															},
															defaults : {
																labelAlign : 'right',
																labelSeparator : ''
															},
															items : [
																	{
																		xtype : 'customtextfield',
																		fieldLabel : 'MI',
																		labelWidth : 120,
																		anchor : '15%',
																		maxWidth : 150,
																		margin : '5 0 0 10',
																		name : 'mi'
																	},
																	{
																		xtype : 'checkbox',
																		fieldLabel : 'CFWT Exempt',
																		inputValue : 1,
																		uncheckedValue : 0,
																		margin : '5 0 0 10',
																		name : 'cfwtExempt'
																	} ]
														},
														{
															xtype : 'combo',
															selectOnFocus : true,
															fieldLabel : 'Employee Type',
															valueField : 'employeeType',
															displayField : 'description',
															queryMode : 'local',
															forceSelection : true,
															allowBlank : false,
															anchor : '30%',
															maxWidth : 300,
															margin : '5 0 0 10',
															 bind : {
																store : '{employeeTypeComboList}'
															},
															listConfig : {
																 minWidth : 500
															},
															reference : 'cmbEorDataEmployeeType',
															name : 'employeeType',
															listeners : {
																select : 'onEmployeeTypeComboSelect'
															}
														},
														{
															xtype : 'combo',
															selectOnFocus : true,
															fieldLabel : 'Ethnicity',
															valueField : 'idEthnicity',
															displayField : 'valueEthnicity',
															queryMode : 'local',
															forceSelection : true,
															anchor : '30%',
															maxWidth : 300,
															margin : '5 0 0 10',
															 bind : {
																store : '{employeeEthnicityList}'
															},
															listConfig : {
																 minWidth : 200
															},
															name : 'ethnicity'
														},
														{
															xtype : 'textfield',
															fieldLabel : 'Phone 2',
															reference : 'txtPhone2',
															margin : '5 0 0 10',
															anchor : '25%',
															maxWidth : 250,
															name : 'phone2',
															plugins : [ new CapsPay.util.InputTextMask(
																	'999-999-9999') ]
														},
														{
															xtype : 'customtextfield',
															fieldLabel : 'Warning',
															margin : '5 0 0 10',
															anchor : '40%',
															maxWidth : 400,
															name : 'warning'
														},
														{
															xtype : 'customtextfield',
															fieldLabel : 'Check Memo',
															margin : '5 0 0 10',
															anchor : '40%',
															maxWidth : 400,
															name : 'checkMemo'
														},
														{
															xtype : 'customtextfield',
															fieldLabel : 'Home Department',
															margin : '5 0 0 10',
															anchor : '40%',
															maxWidth : 400,
															name : 'homeDepartment'
														},
														{
															xtype : 'datefield',
															fieldLabel : 'Rehire Date',
															margin : '5 0 0 10',
															anchor : '23%',
															maxWidth : 230,
															itemId : 'rehireDate',
															vtype : 'daterange',
															startDateField: 'eorHireDate',
															reference : 'dtRehireDate',
															name : 'rehireDate'
														} ]
											} ]
								},
								{
									xtype : 'panel',
									title : 'Permanent Address',
									tools : [ {
										type : 'restore',
										callback : function() {
											// show help here
										}
									} ],
									items : [ {
										xtype : 'fieldcontainer',
										anchor : '100%',
										layout : {
											type : 'hbox',
											pack : 'start'
										},
										items : [
												{
													xtype : 'fieldcontainer',
													anchor : '100%',
													layout : {
														type : 'vbox',
														pack : 'start'
													},
													defaults : {
														labelWidth : 100,
														labelSeparator : ''
													},
													items : [
															{
																xtype : 'customtextfield',
																fieldLabel : 'Address1',
																margin : '5 0 0 5',
																anchor : '40%',
																maxWidth : 400,
																name : 'address1'
															},
															{
																xtype : 'customtextfield',
																fieldLabel : 'City',
																margin : '5 0 0 5',
																anchor : '40%',
																maxWidth : 400,
																name : 'city'
															},
															{
																xtype : 'numberfield',
																fieldLabel : 'Zip',
																hideTrigger : true,
																keyNavEnabled : false,
																mouseWheelEnabled : false,
																margin : '5 0 0 5',
																anchor : '40%',
																maxWidth : 400,
																name : 'zip'
															},
															{
																xtype : 'displayfield',
																fieldLabel : 'Update UserId',
																margin : '5 0 0 5',
																anchor : '40%',
																maxWidth : 400,
																name : 'updateUser'
															} ]
												},
												{
													xtype : 'fieldcontainer',
													anchor : '100%',
													layout : {
														type : 'vbox',
														pack : 'start'
													},
													defaults : {
														labelWidth : 100,
														labelSeparator : ''
													},
													items : [
															{
																xtype : 'customtextfield',
																fieldLabel : 'Address2',
																margin : '5 0 0 10',
																anchor : '40%',
																maxWidth : 400,
																name : 'address2'
															},
															{
																xtype : 'fieldcontainer',
																anchor : '100%',
																layout : {
																	type : 'hbox',
																	pack : 'start'
																},
																defaults : {
																	labelSeparator : ''
																},
																items : [
																		{
																			xtype : 'combo',
																			selectOnFocus : true,
																			fieldLabel : 'State',
																			valueField : 'state',
																			displayField : 'name',
																			queryMode : 'local',
																			forceSelection : true,
																			anchor : '20%',
																			maxWidth : 200,
																			margin : '5 0 0 10',
																			bind : {
																				store : '{stateList}'
																			},
																			listConfig : {
																				minWidth : 200
																			},
																			name : 'state'
																		},
																		{
																			xtype : 'combo',
																			selectOnFocus : true,
																			fieldLabel : 'Country',
																			labelWidth : 60,
																			valueField : 'iso',
																			displayField : 'name',
																			value : Helper.getDefaultCountry(),
																			queryMode : 'local',
																			//forceSelection : true,
																			anchor : '30%',
																			maxWidth : 300,
																			margin : '5 0 0 10',
																			bind : {
																				store : '{countryList}'
																			},
																			listConfig : {
																				minWidth : 200
																			},
																			name : 'country',
																			listeners : {
																				select : 'onCountryComboSelect'
																			}
																		} ]
															},
															{
																xtype : 'displayfield',
																fieldLabel : 'Address Geocode',
																labelWidth : 120,
																anchor : '30%',
																maxWidth : 300,
																margin : '0 0 0 10',
																name : 'addressGeocode'
															},
															{
																xtype : 'displayfield',
																fieldLabel : 'Update Date',
																anchor : '30%',
																maxWidth : 300,
																margin : '0 0 0 10',
																name : 'updateDatetime'
															} ]
												} ]
									} ]
								},
								{
									xtype : 'tbspacer',
									height : 1
								},
								{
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
									layout : 'fit',
									items : [ {
										xtype : 'fieldcontainer',
										// anchor : '100%',
										layout : {
											type : 'hbox',
											pack : 'start'
										},
										items : [
												{
													xtype : 'fieldcontainer',
													// anchor : '100%',
													layout : {
														type : 'vbox',
														pack : 'start'
													},
													defaults : {
														labelWidth : 100,
														labelSeparator : ''
													},
													items : [
															{
																xtype : 'customtextfield',
																fieldLabel : 'Address1',
																margin : '5 0 0 5',
																anchor : '40%',
																maxWidth : 400,
																name : 'address1'
															},
															{
																xtype : 'customtextfield',
																fieldLabel : 'City',
																margin : '5 0 0 5',
																anchor : '40%',
																maxWidth : 400,
																name : 'city'
															},
															{
																xtype : 'numberfield',
																fieldLabel : 'Zip',
																hideTrigger : true,
																keyNavEnabled : false,
																mouseWheelEnabled : false,
																margin : '5 0 0 5',
																anchor : '40%',
																maxWidth : 400,
																name : 'zip'
															},
															{
																xtype : 'displayfield',
																fieldLabel : 'Blank',
																labelStyle : 'visibility:hidden',
																margin : '0 0 0 10'
															},
															{
																xtype : 'displayfield',
																fieldLabel : 'Update UserId',
																margin : '5 0 0 5',
																anchor : '40%',
																maxWidth : 400,
																name : 'updateUser'
															} ]
												},
												{
													xtype : 'fieldcontainer',
													anchor : '100%',
													layout : {
														type : 'vbox',
														pack : 'start'
													},
													defaults : {
														labelWidth : 100,
														labelSeparator : ''
													},
													items : [
															{
																xtype : 'customtextfield',
																fieldLabel : 'Address2',
																margin : '5 0 0 10',
																anchor : '40%',
																maxWidth : 400,
																name : 'address2'
															},
															{
																xtype : 'fieldcontainer',
																anchor : '100%',
																layout : {
																	type : 'hbox',
																	pack : 'start'
																},
																defaults : {
																	labelSeparator : ''
																},
																items : [
																		{
																			xtype : 'combo',
																			selectOnFocus : true,
																			fieldLabel : 'State',
																			valueField : 'state',
																			displayField : 'name',
																			queryMode : 'local',
																			forceSelection : true,
																			anchor : '20%',
																			maxWidth : 200,
																			margin : '5 0 0 10',
																			bind : {
																				store : '{stateList}'
																			},
																			listConfig : {
																				minWidth : 200
																			},
																			name : 'state'
																		},
																		{
																			xtype : 'combo',
																			selectOnFocus : true,
																			fieldLabel : 'Country',
																			labelWidth : 60,
																			valueField : 'iso',
																			displayField : 'name',
																			value : Helper.getDefaultCountry(),
																			queryMode : 'local',
																			//forceSelection : true,
																			anchor : '30%',
																			maxWidth : 300,
																			margin : '5 0 0 10',
																			bind : {
																				store : '{countryList}'
																			},
																			listConfig : {
																				minWidth : 200
																			},
																			name : 'country'
																		} ]
															},
															{
																xtype : 'displayfield',
																fieldLabel : 'Address Geocode',
																labelWidth : 120,
																anchor : '30%',
																maxWidth : 300,
																margin : '0 0 0 10',
																name : 'addressGeocode'
															},
															{
																xtype : 'checkbox',
																// fieldLabel :
																// 'Is Active',
																inputValue : 1,
																uncheckedValue : 0,
																margin : '0 0 0 10',
																name : 'isActive',
																boxLabel : 'Is Active'
															},
															{
																xtype : 'displayfield',
																fieldLabel : 'Update Date',
																anchor : '30%',
																maxWidth : 300,
																margin : '0 0 0 10',
																name : 'updateDatetime'
															} ]
												} ]
									} ]
								},
								{
									xtype : 'tbspacer',
									height : 2
								},
								{
									xtype : 'panel',
									title : 'W4 Federal data',
									layout : 'fit',
									reference : 'feldsetW4Federal',
//									disabled : true,
									items : [ {
										xtype : 'fieldcontainer',
										// anchor : '100%',
										layout : {
											type : 'hbox',
											pack : 'start'
										},
										items : [
												{
													xtype : 'fieldcontainer',
													// anchor : '100%',
													layout : {
														type : 'vbox',
														pack : 'start'
													},
													defaults : {
														labelWidth : 100,
														labelSeparator : ''
													},
													items : [
															{
																xtype : 'combo',
																selectOnFocus : true,
																fieldLabel : 'Filing Status',
																valueField : 'filingStatus',
																displayField : 'filingStatusDesc',
																value : '1',
																queryMode : 'local',
																forceSelection : true,
																anchor : '40%',
																maxWidth : 400,
																margin : '5 0 0 5',
																bind : {
																	store : '{filingStatusList}',
																	disabled : '{rfLookIRSStatus.checked}'
																},
																listConfig : {
																	minWidth : 200
																},
																name : 'filingStatus',
																reference : 'cmbFilingStatus',
																listeners : {
																	select : 'onFilingComboSelect'
																}
															},
															{
																xtype : 'customnumberfield',
																fieldLabel : 'Additional Wh',
																margin : '5 0 0 5',
																anchor : '20%',
																maxWidth : 200,
																reference : 'nfAdditionalWh',
																name : 'additionalWh'
															},
															{
																xtype : 'checkbox',
																fieldLabel : 'Sui Res State',
																inputValue : 1,
																uncheckedValue : 0,
																margin : '5 0 0 5',
																reference : 'cbSuiResState',
																name : 'suiResState'
															},
															{
																xtype : 'displayfield',
																fieldLabel : 'Effective Date',
																margin : '5 0 0 5',
																anchor : '40%',
																value : Ext.util.Format.date(new Date(),'m/d/Y'),
//																format : Helper.getDefaultDateFormat(),
																maxWidth : 400,
																name : 'effectiveDate'
															} ]
												},
												{
													xtype : 'fieldcontainer',
													anchor : '100%',
													layout : {
														type : 'vbox',
														pack : 'start'
													},
													defaults : {
														labelWidth : 120,
														labelSeparator : ''
													},
													items : [
															{
																xtype : 'numberfield',
																fieldLabel : 'Num Allowances',
																hideTrigger : true,
																keyNavEnabled : false,
																mouseWheelEnabled : false,
																margin : '5 0 0 10',
																anchor : '20%',
																maxWidth : 200,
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
																margin : '5 0 0 10',
																reference : 'cbFwtExempt',
																name : 'fwtExempt'
															},
															{
																xtype : 'checkbox',
																fieldLabel : 'Specify Sui State',
																inputValue : 1,
																uncheckedValue : 0,
																margin : '5 0 0 10',
																reference : 'cbSpecifySuiState',
																name : 'specifySuiState'
															},
															{
																xtype : 'displayfield',
																fieldLabel : 'Update UserId',
																anchor : '30%',
																maxWidth : 300,
																margin : '0 0 0 10',
																name : 'updateUser'
															} ]
												},
												{
													xtype : 'fieldcontainer',
													anchor : '100%',
													layout : {
														type : 'vbox',
														pack : 'start'
													},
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
																margin : '5 0 0 10',
																reference : 'rfLookIRSStatus',
																name : 'lookIRSStatus'
															},
															{
																xtype : 'datefield',
																fieldLabel : 'Exempt Expiry',
																anchor : '23%',
																maxWidth : 230,
																margin : '5 0 0 10',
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
																anchor : '20%',
																maxWidth : 200,
																margin : '5 0 0 10',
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
																anchor : '30%',
																maxWidth : 300,
																margin : '0 0 0 10',
																name : 'updateDatetime'
															} ]
												} ]
									} ]
								},
								{
									xtype : 'tbspacer',
									height : 1
								},
								{
									xtype : 'panel',
									title : 'Notes',
									layout : {
										type : 'vbox',
//										align : 'stretch',
										pack : 'start'
									},
									items : [{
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
											// flex : 1,
											minWidth : 120
										}, {
											text : 'Date',
											dataIndex : 'date',
											// flex : 1,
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
											pack:'center'
										},
										items : [ {
											xtype : 'button',
											text : 'Add / Update',
											handler : 'onAddUpdateBtnClick'//onSaveBtnClick
										}, {
											xtype : 'button',
											text : 'Clear',
											margin : '0 0 0 10',
											handler : 'onClearBtnClick'
										},{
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
										// anchor : '80%',
										items : [ {
											xtype : 'displayfield',
											fieldLabel : 'Updated Userid',
											name : 'updateUser'
										}, {
											xtype : 'tbspacer',
											width : 90
										}, {
											xtype : 'displayfield',
											fieldLabel : 'Update Date',
											name : 'updateDatetime'
										} ]
									}]
								}]
					}

					]

				});