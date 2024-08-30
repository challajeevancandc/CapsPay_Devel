/**
 * Main's eor - Eor Employee -> Deductions view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeData', {
	extend : 'Ext.container.Container',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters'],
	xtype : 'eoremployee-data',
	bodyPadding : 5,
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
		reference : 'eorEmployeeDataForm',
		bodyPadding : 5,
		margin : '5',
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
			xtype : 'form',
			border : false,
			reference : 'eorEmployeeDataDetails',
			items : [{
				xtype : 'container',
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					xtype : 'container',
					layout : 'vbox',
					defaults : {
						labelWidth : 100,
						labelSeparator : ''
					},
					items : [{
						xtype : 'hiddenfield',
						hidden : true,
						reference : 'eorEmployeeMasterId',
						name : 'eorEmployeeMasterId'
					}, {
						xtype : 'hiddenfield',
						hidden : true,
						reference : 'eorEmployeeId',
						name : 'eorEmployeeId'
					}, {
						xtype : 'hiddenfield',
						reference : 'txtUpdateCount',
						name : 'updateCount'
					}, {
						xtype : 'textfield',
						hidden : true,
						name : 'employeeUpdateCount'
					}, {
						xtype : 'hiddenfield',
						hidden : true,
						name : 'eorEmployeeCorporationId'
					}, {
						xtype : 'hiddenfield',
						name : 'isSsnVerified'
					}, {
						xtype : 'hiddenfield',
						name : 'isDirectDeposit'
					}, {
						xtype : 'fieldcontainer',
						layout : 'hbox',
						anchor : '100%',
						width : 280,
						defaults : {
							layout : '100%',
							labelSeparator : ''
						},
						items : [{
							xtype : 'textfield',
							fieldLabel : 'SSN',
							width : 210,
							labelWidth : 100,
							allowBlank : false,
							maskType : 'ssn',
							maskRe : /[+0-9]/,
							reference : 'txtEmployeeDataSSN',
							name : 'ssn',
							tabIndex : 1
						}, {
							xtype : 'displayfield',
							fieldLabel : 'SSN',
							fieldCls : 'displayfield-crew',
							width : 170,
							labelWidth : 100,
							hidden : true,
							reference : 'dspEmployeeDataSSN'
						}, {
							xtype : 'checkbox',
							fieldLabel : 'Unlock',
							labelWidth : 40,
							width : 90,
							hidden : true,
							inputValue : 1,
							uncheckedValue : 0,
							margin : '0 0 0 10',
							name : 'unlockSSN',
							reference : 'unlockSSN',
							listeners : {
								change : 'onCheckedUnlockSSN'
							}
						}, {
							xtype : 'checkbox',
							fieldLabel : 'Lock',
							labelWidth : 40,
							width : 50,
							//maxWidth : 70,
							hidden : true,
							inputValue : 1,
							uncheckedValue : 0,
							margin : '0 0 0 10',
							name : 'lockSSN',
							reference : 'lockSSN',
							listeners : {
								change : 'onCheckedLockSSN'
							}
						}]
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Last Name',
						width : 275,
						maxLength : 45,
						vtype : 'name',
						allowBlank : false,
						name : 'lastName',
						reference : 'txtLastName',
						tabIndex : 2
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Last Name',
						fieldCls : 'displayfield-crew',
						width : 275,
						maxLength : 45,
						hidden : true,
						reference : 'dspLastName'
					}, {
						xtype : 'container',
						layout : 'hbox',
						anchor : '100%',
						margin : '5 0 0 0',
						defaults : {
							labelSeparator : '',
							layout : '100%'
						},
						items : [{
							xtype : 'combo',
							selectOnFocus : true,
							fieldLabel : 'Gender',
							forceSelection : true,
							width : 210,
							bind : {
								store : '{employeeGenderList}'
							},
							valueField : 'genderId',
							displayField : 'genderName',
							queryMode : 'local',
							allowBlank : false,
							reference : 'cmbGender',
							name : 'gender',
							tabIndex : 3
						}, {
							xtype : 'displayfield',
							fieldLabel : 'Gender',
							fieldCls : 'displayfield-crew',
							width : 210,
							hidden : true,
							reference : 'dspGender'
						}, {
							xtype: 'checkbox',
							fieldLabel: 'Non-Binary',
							labelWidth: 70,
							width: 90,
							inputValue: 1,
							uncheckedValue: 0,
							margin : '7 0 0 5',
							name: 'isNonBinary',
							reference: 'cdIsNonBinary',
							tabIndex: 3
						}]
					},{
						xtype : 'datefield',
						fieldLabel : 'Birth Date',
						width : 210,
						allowBlank : false,
						format : Helper.getDefaultDateFormat(),
						maxValue : new Date(),
						reference : 'dtEmployeeBirthDate',
						name : 'birthDate',
						listeners : {
							change : 'onBirthDateSelect',
							specialkey : 'onBirthDateEnterKeyPressed'
						},
						tabIndex : 5
					}, {
						xtype : 'textfield',
						fieldLabel : 'Email',
						width : 275,
						maxLength : 100,
						vtype : 'multipleMails',
						name : 'email',
						tabIndex : 6
					}, {
						xtype : 'container',
						layout : 'hbox',
						anchor : '100%',
						defaults : {
							labelSeparator : '',
							labelWidth : 100
						},
						items : [{
							xtype : 'checkbox',
							fieldLabel : 'Pay to Agent',
							inputValue : 1,
							uncheckedValue : 0,
							reference : 'cbPayToAgent',
							name : 'isPayToAgent',
							tabIndex : 7
						}, {
							xtype : 'hiddenfield',
							fieldLabel : 'Agent Id',
							hidden : true,
							reference : 'nfAgentId',
							name : 'agentId'
						}, {
							xtype : 'textfield',
							fieldLabel : 'Agent Number',
							labelWidth : 90,
							margin : '0 0 0 20',
							width : 150,
							bind : {
								disabled : '{!cbPayToAgent.checked}'
							},
							reference : 'nfAgentNumber',
							name : 'agentNum',
							listeners : {
								change : 'onAgentNumberChange',
								specialkey : 'onAgentNumberEnterClick'
							},
							tabIndex : 7
						}, {
							xtype : 'button',
							iconCls : 'magnifier-icon',
							margin : '0 0 0 5',
							tooltip : 'Find Agent',
							bind : {
								disabled : '{!cbPayToAgent.checked}'
							},
							listeners : {
								click : 'onFindAgentBtnClick'
							},
							tabIndex : 7
						}]
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Pay Frequency',
						margin : '10 0 0 0',
						forceSelection : true,
						width : 210,
						valueField : 'payFrequencyId',
						displayField : 'payFrequencyValue',
						value : 'W',
						queryMode : 'local',
						allowBlank : false,
						bind : {
							store : '{payFrequencyList}'
						},
						name : 'payFrequency',
						tabIndex : 8
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Home Venue',
						margin : '5 0 0 0',
						width : 275,
						maxLength: 10,
						name : 'homeVenue',
						tabIndex : 9
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Client',
						margin : '5 0 0 0',
						forceSelection : true,
						width : 275,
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
						},
						tabIndex : 10
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Completed I9 Received',
						reference : 'completedI9ReceivedCb',
						name : 'isCompletedI9Received',
						inputValue : 1,
						uncheckedValue : 0,
						labelWidth : 130,
						tabIndex : 11
					}, {
						xtype : 'displayfield',
						margin : '5 0 0 0',
						fieldLabel : 'Update Userid',
						name : 'userId'
					}]
				}, {
					xtype : 'container',
					margin : '0 0 0 10',
					layout : 'vbox',
					defaults : {
						labelWidth : 100,
						labelSeparator : ''
					},
					items : [{
						xtype : 'customtextfield',
						fieldLabel : 'ETC Employee ID',
						width : 210,
						maxLength : 10,
						vtype : 'alphanum',
						reference : 'txtAlternateID',
						name : 'alternateEmployeeID',
						tabIndex : 1
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'First Name',
						width : 275,
						maxLength : 45,
						vtype : 'name',
						allowBlank : false,
						name : 'firstName',
						reference : 'txtFirstName',
						tabIndex : 2
					}, {
						xtype : 'displayfield',
						fieldLabel : 'First Name',
						fieldCls : 'displayfield-crew',
						width : 275,
						maxLength : 45,
						hidden : true,
						reference : 'dspFirstName'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Citizen Status',
						forceSelection : true,
						width : 210,
						bind : {
							store : '{employeeCitizenStatusList}'
						},
						valueField : 'citizenId',
						displayField : 'citizenDes',
						queryMode : 'local',
						allowBlank : false,
						reference : 'cmbEmployeeCitizen',
						name : 'citizenStatus',
						listeners : {
							change : 'onCitizenStatusComboSelect'
						},
						tabIndex : 3
					}, {
						xtype : 'datefield',
						fieldLabel : 'EOR Hire Date',
						width : 210,
						allowBlank : false,
						format : Helper.getDefaultDateFormat(),
						reference : 'dtEorHireDate',
						name : 'eorHireDate',
						listeners : {
							change : 'doBirthDateHireDateCheck'
						},
						tabIndex : 5
					}, {
						xtype : 'textfield',
						fieldLabel : 'Phone 1',
						width : 210,
						maskType : 'phone',
						maskRe : /[+0-9]/,
						name : 'phone1',
						tabIndex : 6
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Agent Name',
						reference : 'nfAgentName',
						name : 'agentName',
						margin : '5 0 0 0',
						tabIndex : 7
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Expenses on Separate Check',
						labelWidth : 190,
						width : 190,
						inputValue : 1,
						uncheckedValue : 0,
						name : 'isExpenseOnSepCheck',
						tabIndex : 8
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Home Division',
						width : 275,
						maskRe :/^[A-Za-z0-8_]*$/,
                        maxLength: 8,
                        enforceMaxLength : true,
						name : 'homeDivision',
						tabIndex : 9
					}, {
						xtype : 'datefield',
						fieldLabel : 'Client Hire Date',
						width : 210,
						format : Helper.getDefaultDateFormat(),
						reference : 'dfClientHireDate',
						name : 'clientHireDate',
						tabIndex : 10
					}, {
						xtype : 'datefield',
						fieldLabel : 'Term Date 1',
						width : 210,
						format : Helper.getDefaultDateFormat(),
						reference : 'dfClientTermDate1',
						name : 'clientTermDate1',
						tabIndex : 11
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update Date',
						width : 275,
						name : 'updateDatetime'
					}]
				}, {
					xtype : 'container',
					margin : '0 0 0 10',
					layout : 'vbox',
					defaults : {
						labelWidth : 120,
						labelSeparator : ''
					},items : [ {
						xtype : 'container',
						layout : 'hbox',
						defaults : {
							labelSeparator : ''
						},
					items : [{
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Status',
						labelWidth : 120,
						forceSelection : true,
						width : 230,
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
							change : 'onEmployeeStatusComboSelect'
						},
						tabIndex : 1
					}, {
							xtype: 'checkbox',
							fieldLabel: 'W9 Received',
							labelWidth : 75,
							width : 100,
							margin : '0 0 0 120',
							inputValue : 1,
							uncheckedValue : 0,
							hidden : true,
							reference : 'w9Received',
							listeners : {
								change : 'onW9ReceivedChange'
							},
							name : 'isW9Received',
							tabIndex : 4
						}]
						}
						
						
						, {
						xtype : 'container',
						layout : 'hbox',
						defaults : {
							labelSeparator : ''
						},
						items : [{
							xtype : 'datefield',
							fieldLabel : 'Term Date',
							margin : '5 0 0 0',
							labelWidth : 120,
							disabled : true,
							width : 230,
							format : Helper.getDefaultDateFormat(),
							reference : 'dtTermDate',
							name : 'termDate',
							tabIndex : 2
						}, {
							xtype : 'customtextfield',
							fieldLabel : 'MI',
							labelWidth : 20,
							width : 55,
							margin : '5 0 0 10',
							maxLength : 2,
							name : 'middleInitial',
							tabIndex : 2
						}, {
							xtype : 'datefield',
							fieldLabel : 'Last W9 Verified Date',
							margin : '5 0 0 10',
							labelWidth : 120,
							width : 230,
							format : Helper.getDefaultDateFormat(),
							hidden : true,
							reference : 'lastW9VerifiedDate',
							name : 'lastW9VerifiedDate',
							tabIndex : 4
						}]
					}, {
						xtype : 'container',
						layout : 'hbox',
						anchor : '100%',
						margin : '5 0 0 0',
						defaults : {
							labelSeparator : '',
							labelWidth : 120
						},
						items : [{
							xtype : 'combo',
							selectOnFocus : true,
							fieldLabel : 'Employee Type',
							forceSelection : true,
							width : 295,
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
								change : 'onEmployeeTypeComboSelect'
							},
							tabIndex : 3
						}, {
							xtype : 'datefield',
							fieldLabel : 'NRA Expiry Date',
							margin : '0 0 0 20',
							labelWidth : 100,
							width : 210,
							format : Helper.getDefaultDateFormat(),
							hidden : true,
							reference : 'dfNraExpiryDate',
							name : 'nraExpiryDate',
							tabIndex : 3
						},{
							xtype : 'combo',
							selectOnFocus : true,
							fieldLabel : 'Corporation Type',
							margin : '0 0 0 10',
							hidden : true,
							//forceSelection : true,
							labelWidth: 120,
							width : 295,
							bind : {
								store : '{corporationTypeComboList}'
							},
							valueField : 'corpType',
							displayField : 'corporationTypeValue',
							queryMode : 'local',
							reference : 'corpType',
							name : 'corpType',
							tabIndex : 4
						}]
					}, {
					xtype : 'container',
					layout : 'hbox',
					anchor : '100%',
					margin : '5 0 0 0',
					defaults : {
						labelSeparator : '',
						labelWidth : 120
					},
					items : [{
							xtype : 'combo',
							selectOnFocus : true,
							fieldLabel : 'Ethnicity',
							//margin : '5 0 0 0',
							width : 295,
							bind : {
								store : '{employeeEthnicityList}'
							},
							valueField : 'idEthnicity',
							displayField : 'valueEthnicity',
							queryMode : 'local',
							name : 'ethnicity',
							tabIndex : 5
						}]
					}, {
						xtype : 'textfield',
						fieldLabel : 'Phone 2',
						width : 230,
						margin : '5 0 0 0',
						maskType : 'phone',
						maskRe : /[+0-9]/,
						name : 'phone2',
						tabIndex : 6
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Warning',
						margin : '5 0 0 0',
						width : 295,
						name : 'warningMessage',
						tabIndex : 7
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Check Memo',
						margin : '5 0 0 0',
						width : 295,
						maxLength : 150,
						name : 'checkMemo',
						tabIndex : 8
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Home Department',
						margin : '5 0 0 0',
						width : 295,
						maxLength: 10,
						name : 'homeDepartment',
						tabIndex : 9
					}, {
						xtype : 'container',
						layout : 'hbox',
						anchor : '100%',
						margin : '5 0 0 0',
						defaults : {
							labelSeparator : ''
						},
						items : [{
							xtype : 'datefield',
							fieldLabel : 'Rehire Date',
							format : Helper.getDefaultDateFormat(),
							width : 230,
							labelWidth : 120,
							reference : 'dtRehireDate',
							name : 'rehireDate',
							tabIndex : 10
						}, {
							xtype : 'textfield',
							fieldLabel : 'Alternate ID',
							margin : '0 0 0 10',
							width : 180,
							labelWidth : 70,
							vtype : 'number',
							disabled : true,
							minLength : 1,
							maxLength : 6,
							reference : 'tfClientEmployeeAlternateID',
							name : 'clientEmployeeAlternateID',
							tabIndex : 10
						}]
					}, {
						xtype : 'datefield',
						fieldLabel : 'Term Date 2',
						margin : '5 0 0 0',
						format : Helper.getDefaultDateFormat(),
						width : 230,
						reference : 'dtClientTermDate2',
						name : 'clientTermDate2',
						tabIndex : 11
					}, {
						xtype : 'container',
						layout : 'hbox',
						anchor : '100%',
						margin : '5 0 0 0',
						defaults : {
							labelSeparator : ''
						},
						items : [{
							xtype : 'checkbox',
							fieldLabel : 'My CNC Paystub Notification',
							margin : '5 0 0 0',
							width : 180,
							labelWidth : 180,
							inputValue : 1,
							uncheckedValue : 0,
							reference : 'paystubNotification',
							name : 'paystubNotificationOptIn',
							tabIndex : 11
						}, {
							xtype : 'checkbox',
							fieldLabel : 'Paperless W2',
							margin : '5 0 0 25',
							width : 230,
							labelWidth : 120,
							inputValue : 1,
							uncheckedValue : 0,
							reference : 'isPaperlessW2',
							name : 'isPaperlessW2OptIn',
							tabIndex : 11
						}]
					}]
				}]
			}]
		},
		
	// Letter of Indemnification (LOI)
		{
			xtype : 'fieldset',
			title : 'Letter of Indemnification (LOI)',
			reference : 'letterOfIndemnification',
			hidden : true,
			items : [{
				xtype : 'form',
				border : false,
				reference : 'eorEmployeeDataLOIForm',
				items : [{
					xtype : 'container',
					margin : 5,
					layout : {
						type : 'column',
						pack : 'start'
					},
					items : [{
						xtype : 'container',
						layout : 'vbox',
						defaults : {
							labelWidth : 100,
							labelSeparator : ''
						},
						items : [{
							xtype : 'checkbox',
							fieldLabel : 'LOI Received',
							reference : 'loiReceived',
							name : 'isLOIReceived',
							inputValue : 1,
							width : 100,
							uncheckedValue : 0,
							labelWidth : 80,
							listeners : {
							change : 'onLOIReceivedChange'
							},
							tabIndex : 11
						}]
					},{
						xtype : 'container',
						layout : 'vbox',
						defaults : {
							labelWidth : 100,
							labelSeparator : ''
						},
						items : [{
							xtype : 'datefield',
							fieldLabel : 'LOI Received Date',
							margin : '0 0 0 20',
							labelWidth : 100,
							width : 210,
							format : Helper.getDefaultDateFormat(),
							hidden : false,
							reference : 'loiReceivedDate',
							name : 'isLOIReceivedDate',
							listeners : {
								change : 'onChangeLOIReceivedDate'
							},
							tabIndex : 11
						}]
					}, {
						xtype : 'container',
						margin : '0 0 0 10',
						layout : 'vbox',
						defaults : {
							labelWidth : 100,
							labelSeparator : ''
						},
						items : [{
							xtype : 'datefield',
							fieldLabel : 'LOI Expiry Date',
							margin : '0 0 0 10',
							labelWidth : 90,
							width : 210,
							format : Helper.getDefaultDateFormat(),
							hidden : false,
							reference : 'loiExpiryDate',
							name : 'isLOIExpiryDate',
							tabIndex : 11
						}]
					}]
				},{
				xtype : 'container',
				layout : {
					type : 'hbox',
					pack : 'start'
				},
				defaults : {
					labelWidth : 120,
					labelSeparator : ''
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Update UserId',
					margin : '5 0 0 5',
					width : 300,
					name : 'loiUserId',
					reference : 'loiUpdateUserId'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Update UserId',
					margin : '5 0 0 5',
					width : 300,
					hidden : true,
					name : 'loiUpdatedBy',
					reference : 'loiUpdatedBy'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Update Date',
					margin : '5 0 0 10',
					width : 300,
					name : 'loiUpdateDatetime',
					reference : 'loiUpdateDate'
				}]
			}]
		  }]
		},
		
		// Permanent Address
		{
			xtype : 'fieldset',
			title : 'Permanent Address',
			items : [{
				xtype : 'form',
				border : false,
				reference : 'eorEmployeeDataPRForm',
				items : [{
					xtype : 'container',
					margin : 5,
					layout : {
						type : 'column',
						pack : 'start'
					},
					items : [{
						xtype : 'container',
						layout : 'vbox',
						defaults : {
							labelWidth : 100,
							labelSeparator : ''
						},
						items : [{
							xtype : 'hiddenfield',
							fieldLabel : 'Permanent EorEmployeeAddress Id',
							name : 'pEorEmployeeAddressId'
						}, {
							xtype : 'customtextfield',
							fieldLabel : 'Address 1',
							width : 275,
							allowBlank : false,
							name : 'pAddressLine1',
							tabIndex : 11
						}, {
							xtype : 'customtextfield',
							fieldLabel : 'City',
							width : 275,
							allowBlank : false,
							name : 'pCity',
							tabIndex : 12
						}, {
							xtype : 'customtextfield',
							fieldLabel : 'Zip',
							width : 275,
							reference : 'pZip',
							name : 'pZip',
							tabIndex : 13
						}, {
							xtype : 'displayfield',
							fieldLabel : 'Update Userid',
							name : 'pUserId'
						}]
					}, {
						xtype : 'container',
						margin : '0 0 0 10',
						layout : 'vbox',
						defaults : {
							labelWidth : 100,
							labelSeparator : ''
						},
						items : [{
							xtype : 'customtextfield',
							fieldLabel : 'Address 2',
							width : 275,
							name : 'pAddressLine2',
							tabIndex : 11
						}, {
							xtype : 'container',
							layout : 'hbox',
							anchor : '100%',
							defaults : {
								labelSeparator : '',
								labelWidth : 100
							},
							items : [{
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'State',
								forceSelection : true,
								width : 160,
								bind : {
									store : '{stateComboList}'
								},
								listConfig : {
									minWidth : 300
								},
								valueField : 'state',
								displayField : 'state',
								tpl : Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{state} - {name}', '</div>', '</tpl>'),
								queryMode : 'local',
								reference : 'stateCombo',
								name : 'pState',
								tabIndex : 12
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'Country',
								margin : '0 0 0 10',
								labelWidth : 60,
								forceSelection : true,
								width : 210,
								bind : {
									store : '{countryList}'
								},
								valueField : 'iso',
								displayField : 'name',
								value : 'US',
								allowBlank : false,
								queryMode : 'local',
								reference : 'pCountry',
								name : 'pCountry',
								listeners : {
									select : 'onCountryComboSelect'
								},
								tabIndex : 12
							}]
						}, {
							xtype : 'displayfield',
							fieldLabel : 'Address Geocode',
							margin : '5 0 0 0',
							width : 275,
							name : 'pAddressGeocode'
						}, {
							xtype : 'displayfield',
							fieldLabel : 'Update Date',
							width : 275,
							name : 'pUpdateDatetime'
						}]
					}]
				}]
			}]
		},

		// Mailing Address
		{
			xtype : 'fieldset',
			title : 'Mailing Address',
			reference : 'mailingAddressPanel',
			collapsible : true,
			collapsed : true,
			items : [{
				xtype : 'form',
				border : false,
				reference : 'eorEmployeeDataMailingForm',
				items : [{
					xtype : 'container',
					margin : 5,
					layout : {
						type : 'column',
						pack : 'start'
					},
					items : [{
						xtype : 'container',
						layout : 'vbox',
						defaults : {
							labelWidth : 100,
							labelSeparator : ''
						},
						items : [{
							xtype : 'hiddenfield',
							fieldLabel : 'Mailing EorEmployeeAddress Id',
							name : 'mailingEorEmployeeAddressId'
						}, {
							xtype : 'customtextfield',
							fieldLabel : 'Address 1',
							width : 275,
							reference : 'mailingAddressLine1',
							name : 'mailingAddressLine1',
							tabIndex : 13
						}, {
							xtype : 'customtextfield',
							fieldLabel : 'City',
							width : 275,
							reference : 'mailingCity',
							name : 'mailingCity',
							tabIndex : 14
						}, {
							xtype : 'customtextfield',
							fieldLabel : 'Zip',
							width : 275,
							reference : 'mailingZip',
							name : 'mailingZip',
							tabIndex : 15
						}, {
							xtype : 'displayfield',
							fieldLabel : 'Update Userid',
							margin : '23 0 0 0',
							name : 'mailingUserId'
						}]
					}, {
						xtype : 'container',
						margin : '0 0 0 10',
						layout : 'vbox',
						defaults : {
							labelWidth : 100,
							labelSeparator : ''
						},
						items : [{
							xtype : 'customtextfield',
							fieldLabel : 'Address 2',
							width : 275,
							name : 'mailingAddressLine2',
							tabIndex : 13
						}, {
							xtype : 'container',
							layout : 'hbox',
							anchor : '100%',
							defaults : {
								labelSeparator : '',
								labelWidth : 100
							},
							items : [{
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'State',
								forceSelection : true,
								width : 160,
								bind : {
									store : '{stateComboMailingList}'
								},
								listConfig : {
									minWidth : 300
								},
								valueField : 'state',
								displayField : 'state',
								tpl : Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{state} - {name}', '</div>', '</tpl>'),
								queryMode : 'local',
								reference : 'stateComboMailing',
								name : 'mailingState',
								tabIndex : 14
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'Country',
								margin : '0 0 0 10',
								labelWidth : 60,
								forceSelection : true,
								width : 210,
								bind : {
									store : '{countryMailingList}'
								},
								valueField : 'iso',
								displayField : 'name',
								value : 'US',
								queryMode : 'local',
								reference : 'mailingCountry',
								name : 'mailingCountry',
								listeners : {
									select : 'onCountryComboMailingSelect'
								},
								tabIndex : 14
							}]
						}, {
							xtype : 'displayfield',
							fieldLabel : 'Address Geocode',
							margin : '5 0 0 0',
							width : 275,
							name : 'mailingAddressGeocode'
						}, {
							xtype : 'checkbox',
							inputValue : 1,
							uncheckedValue : 0,
							reference : 'isMailingActive',
							name : 'mailingIsMailingActive',
							boxLabel : 'Is Active',
							tabIndex : 15
						}, {
							xtype : 'displayfield',
							fieldLabel : 'Update Date',
							width : 275,
							name : 'mailingUpdateDatetime'
						}]
					}]
				}]
			}]
		},
		// W4 Federal Data		
		{
			xtype : 'fieldset',
			title : 'W4 Federal data',
			reference : 'w4FederalfieldSet',
			items : [{
					xtype : 'checkbox',
					fieldLabel : 'Lock IRS Status',
					inputValue : 1,
					uncheckedValue : 0,
					labelSeparator : '',
					hideLabel: true,
				    boxLabel: 'Lock IRS Status',
					reference : 'rfLookIRSStatus',
					name : 'currentW4FederalIsIrsStatusLock',
					listeners : {
						change : 'onLookIRSStatusChange'
					},
					tabIndex : 16
				}, {
					// Previous W4 Federal Data
					xtype : 'fieldset',
					title : 'Previous W4 Federal data',
					reference : 'feldsetW4Federal',
					items : [{
						xtype : 'form',
						border : false,
						reference : 'eorEmployeeDataFederalForm',
						items : [{
							xtype : 'container',
							margin : 5,
							layout : {
								type : 'column',
								pack : 'start'
							},
							items : [{
								xtype : 'container',
								layout : 'vbox',
								defaults : {
									labelWidth : 100,
									labelSeparator : ''
								},
								items : [{
									xtype : 'hiddenfield',
									fieldLabel : 'EorEmployee W4Fed Id',
									reference : 'eorEmployeeW4FederalId',
									name : 'eorEmployeeW4FederalId'
								}, {
									xtype : 'combo',
									selectOnFocus : true,
									fieldLabel : 'Filing Status',
									forceSelection : true,
									width : 275,
									bind : {
										store : '{filingStatusList}'
									},
									valueField : 'filingStatus',
									displayField : 'filingStatusDesc',
									value : '1',
									queryMode : 'local',
									name : 'w4FederalFilingStatus',
									reference : 'cmbFilingStatus',
									listeners : {
										select : 'onFilingComboSelect'
									},
									tabIndex : 16
								}, {
									xtype : 'customnumberfield',
									fieldLabel : 'Additional Wh',
									width : 210,
									reference : 'nfAdditionalWh',
									name : 'w4FederalAdditionalWh',
									tabIndex : 17
								}, {
									xtype : 'checkbox',
									fieldLabel : 'Sui Res State',
									inputValue : 1,
									uncheckedValue : 0,
									reference : 'cbSuiResState',
									name : 'w4FederalIsSuiResState',
									tabIndex : 18
								}, {
									xtype : 'displayfield',
									fieldLabel : 'Effective Date',
									value : Ext.util.Format.date(new Date(), 'm/d/Y'),
									width : 275,
									name : 'w4FederalEffectiveDate'
								}]
							}, {
								xtype : 'container',
								margin : '0 0 0 10',
								layout : 'vbox',
								defaults : {
									labelWidth : 120,
									labelSeparator : ''
								},
								items : [{
									xtype : 'customnumberfield',
									fieldLabel : 'Num Allowances',
									hideTrigger : true,
									width : 220,
									decimalPrecision : 0,
									reference : 'nfNumAllowances',
									name : 'w4FederalNumAllowances',
									tabIndex : 16
								}, {
									xtype : 'checkbox',
									fieldLabel : 'Fwt Exempt',
									inputValue : 1,
									uncheckedValue : 0,
									reference : 'cbFwtExempt',
									name : 'w4FederalIsFwtExempt',
									tabIndex : 17,
									listeners : {
										change : 'onSelectFwtExpirty'
									}
								}, {
									xtype : 'checkbox',
									fieldLabel : 'Specify Sui State',
									inputValue : 1,
									uncheckedValue : 0,
									reference : 'cbSpecifySuiState',
									name : 'w4FederalIsSpecifySuiState',
									tabIndex : 18
								}, {
									xtype : 'displayfield',
									fieldLabel : 'Update UserId',
									width : 230,
									name : 'w4FederalUserId'
								}]
							}, {
								xtype : 'container',
								margin : '0 0 0 10',
								layout : 'vbox',
								defaults : {
									labelWidth : 100,
									labelSeparator : ''
								},
								items : [{
									xtype : 'displayfield',
									fieldLabel : 'Blank',
									style : 'visibility : hidden'
								}, {
									xtype : 'datefield',
									fieldLabel : 'Exempt Expiry',
									width : 210,
									format : Helper.getDefaultDateFormat(),
									reference : 'dtExemptExpiry',
									name : 'w4FederalExemptExpiry',
									tabIndex : 17
								}, {
									xtype : 'combo',
									selectOnFocus : true,
									fieldLabel : 'Sui State',
									valueField : 'state',
									displayField : 'name',
									queryMode : 'local',
									width : 210,
									bind : {
										store : '{stateList}'
									},
									listConfig : {
										minWidth : 200
									},
									reference : 'cmbSuiState',
									name : 'w4FederalSuiState',
									tabIndex : 18
								}, {
									xtype : 'displayfield',
									fieldLabel : 'Update Date',
									width : 275,
									name : 'w4FederalUpdateDatetime'
								}]
							}]
						}]
					}]
				}, {
					// Current W4 Federal Data
					xtype : 'fieldset',
					title : 'Current W4 Federal data',
					reference : 'feldsetCurrentW4Federal',
					items : [{
						xtype : 'form',
						border : false,
						reference : 'eorEmployeeDataCurrentFederalForm',
						items : [{
							xtype : 'container',
							margin : 5,
							layout : {
								type : 'column',
								pack : 'start'
							},
							items : [{
								xtype : 'container',
								layout : 'vbox',
								defaults : {
									labelWidth : 100,
									labelSeparator : ''
								},
								items : [{
									xtype : 'hiddenfield',
									fieldLabel : 'EorEmployee W4Fed Id',
									reference : 'eorEmployeeCurrentW4FederalId',
									name : 'eorEmployeeCurrentW4FederalId'
								}, {
									xtype : 'combo',
									selectOnFocus : true,
									fieldLabel : '(1c) Filing Status',
									forceSelection : true,
									width : 275,
									bind : {
										store : '{currentFilingStatusList}'
									},
									listConfig : {
										minWidth : 200
									},
									valueField : 'filingStatus',
									displayField : 'filingStatusDesc',
									value : '5',
									queryMode : 'local',
									name : 'currentW4FederalFilingStatus',
									reference : 'cmbCurrentFilingStatus',
									listeners : {
										select : 'onCurrentFilingComboSelect'
									},
									tabIndex : 19
								}, {
									xtype : 'checkbox',
									fieldLabel : '(2) Multiple Jobs',
									reference : 'nfMultipleJobs',
									inputValue : 1,
									uncheckedValue : 0,
									name : 'currentW4FederalIsMultipleJobs',
									tabIndex : 19
								}, {
									xtype : 'customnumberfield',
									fieldLabel : 'Job Pension Total',
									width : 220,
									reference : 'nfCurrentJobPensionTotal',
									name : 'currentW4FederalJobPensionTotal',
									tabIndex : 19,
									maxLength : 16
								}, {
									xtype : 'checkbox',
									fieldLabel : 'Fwt Exempt',
									inputValue : 1,
									uncheckedValue : 0,
									reference : 'cbCurrentFwtExempt',
									name : 'currentW4FederalIsFwtExempt',
									tabIndex : 17,
									listeners : {
										change : 'onSelectCurrentFwtExpirty'
									},
									tabIndex : 19
								}, {
									xtype : 'displayfield',
									fieldLabel : 'Blank',
									style : 'visibility : hidden'
								}, {
									xtype : 'displayfield',
									fieldLabel : 'Effective Date',
									value : Ext.util.Format.date(new Date(), 'm/d/Y'),
									maxWidth : 320,
									name : 'currentW4FederalEffectiveDate'
								}]
							}, {
								xtype : 'container',
								margin : '0 0 0 10',
								layout : 'vbox',
								defaults : {
									labelWidth : 120,
									labelSeparator : ''
								},
								items : [{
									xtype : 'customnumberfield',
									fieldLabel : '(3) Dependent Amounts',
									width : 220,
									reference : 'nfCurrentDependentAmount',
									name : 'currentW4FederalDependentAmounts',
									tabIndex : 20,
									maxLength : 16
								}, {
									xtype : 'customnumberfield',
									fieldLabel : '(4a) Other Income',
									width : 220,
									reference : 'nfCurrentOtherIncome',
									name : 'currentW4FederalOtherIncome',
									tabIndex : 20,
									maxLength : 16
								}, {
									xtype : 'customnumberfield',
									fieldLabel : '(4b) Deductions',
									width : 220,
									reference : 'nfCurrentDeductions',
									name : 'currentW4FederalDeductions',
									tabIndex : 20,
									maxLength : 16
								}, {
									xtype : 'customnumberfield',
									fieldLabel : '(4c) Extra Withholding',
									width : 220,
									reference : 'nfExtraWithholding',
									name : 'currentW4FederalExtraWithholding',
									tabIndex : 20,
									maxLength : 16
								}, {
									xtype : 'datefield',
									fieldLabel : 'Exempt Expiry',
									width : 220,
									format : Helper.getDefaultDateFormat(),
									reference : 'dtCurrentExemptExpiry',
									name : 'currentW4FederalExemptExpiry',
									tabIndex : 20
								}, {
									xtype : 'displayfield',
									fieldLabel : 'Update UserId',
									width : 230,
									name : 'currentW4FederalUserId'
								}]
							}, {
								xtype : 'container',
								margin : '0 0 0 10',
								layout : 'vbox',
								defaults : {
									labelWidth : 100,
									labelSeparator : ''
								},
								items : [{
									xtype : 'checkbox',
									fieldLabel : 'Include GTL Income In FIT',
									inputValue : 1,
									uncheckedValue : 0,
									reference : 'cbCurrentIncludeGTLIncomeInFIT',
									name : 'includeGTLIncomeInFIT',
									tabIndex : 21
								}, {
									xtype : 'checkbox',
									fieldLabel : 'Sui Res State',
									inputValue : 1,
									uncheckedValue : 0,
									reference : 'cbCurrentSuiResState',
									name : 'currentW4FederalIsSuiResState',
									tabIndex : 21
								}, {
									xtype : 'checkbox',
									fieldLabel : 'Specify Sui State',
									inputValue : 1,
									uncheckedValue : 0,
									reference : 'cbCurrentSpecifySuiState',
									name : 'currentW4FederalIsSpecifySuiState',
									tabIndex : 21
								}, {
									xtype : 'combo',
									selectOnFocus : true,
									fieldLabel : 'Sui State',
									valueField : 'state',
									displayField : 'name',
									queryMode : 'local',
									width : 210,
									bind : {
										store : '{stateList}'
									},
									listConfig : {
										minWidth : 200
									},
									reference : 'cmbCurrentSuiState',
									name : 'currentW4FederalSuiState',
									tabIndex : 21
								}, {
									xtype : 'displayfield',
									fieldLabel : 'Blank',
									style : 'visibility : hidden'
								}, {
									xtype : 'displayfield',
									fieldLabel : 'Last Updated Date',
									width : 275,
									name : 'currentW4FederalUpdateDatetime'
								}]
							}]
						}]
					}]
				}]
			}]
	}, {
		xtype : 'fieldset',
		title : 'Notes',
		margin : '0 5 5 5',
		padding : '0 10',
		items : [{
			xtype : 'grid',
			reference : 'eorEmployeeDataNoteGrid',
			modelName : 'CapsPay.model.common.Notes',
			width : '100%',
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
				minWidth : 120
			}, {
				text : 'Date',
				dataIndex : 'updateDatetime',
				minWidth : 120
			}],
			bind : {
				store : '{eorEmployeeDataNoteList}'
			},
			flex : 1,
			split : true,
			listeners : {
				itemclick : 'onEorEmployeeDataNoteSelection'
			}
		}, {
			xtype : 'form',
			border : false,
			reference : 'eorEmployeeDataNoteForm',
			url : 'noteController/saveOrUpdateNote',
			items : [{
				xtype : 'fieldcontainer',
				margin : '10 0',
				layout : {
					type : 'hbox',
					pack : 'center'
				},
				items : [{
					xtype : 'button',
					text : 'Add / Update',
					reference : 'addEorEmployeeDataNote',
					handler : 'onAddUpdateEorEmployeeDataNoteBtnClick'
				}, {
					xtype : 'button',
					text : 'Clear',
					margin : '0 0 0 10',
					reference : 'clearEorEmployeeDataNote',
					handler : 'onClearEorEmployeeDataNoteBtnClick'
				}, {
					xtype : 'button',
					text : 'Delete',
					margin : '0 0 0 10',
					disabled : true,
					reference : 'deleteEorEmployeeDataNote',
					handler : 'onDeleteEorEmployeeDataNoteBtnClick'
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
				allowBlank : false,
				minWidth : 1000,
				maxWidth : 1000,
				height : '20',
				name : 'note',
				tabIndex : 22
			}, {
				xtype : 'container',
				layout : 'hbox',
				padding : 5,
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