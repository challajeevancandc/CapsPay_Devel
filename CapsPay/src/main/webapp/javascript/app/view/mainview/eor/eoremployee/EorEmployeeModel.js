/**
 * Main's eor - Eor Employee details viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.common.EmployeeType', 'CapsPay.model.ComboModel' ],
	alias : 'viewmodel.eor-eoremployee-viewmodel',
	stores : {
		/* Employee Data store */
		commentEmployeeDataList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		//For Employee Type Combo List
		employeeTypeComboList : {
			model : 'CapsPay.model.common.EmployeeType',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getEmployeeTypeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// For Employee Gender Combo List
		employeeGenderList : {
			fields : [ 'idGender', 'valueGender' ],
			data : [ {
				"idGender" : "M",
				"valueGender" : "Male"
			}, {
				"idGender" : "F",
				"valueGender" : "Female"
			}
			// ...
			]
		},
		// For Employee Citizen Status Combo List
		employeeCitizenStatusList : {
			fields : [ 'idCitizen', 'valueCitizen' ],
			data : [ {
				"idCitizen" : "C",
				"valueCitizen" : "Citizen"
			}, {
				"idCitizen" : "G",
				"valueCitizen" : "Green Card"
			}, {
				"idCitizen" : "A",
				"valueCitizen" : "Non-res alien"
			}, {
				"idCitizen" : "N",
				"valueCitizen" : "Non-citizen"
			}
			// ...
			]
		},
		// For Employee Ethnicity Combo List
		employeeEthnicityList : {
			fields : [ 'idEthnicity', 'valueEthnicity' ],
			data : [ {
				"idEthnicity" : "W",
				"valueEthnicity" : "White"
			}, {
				"idEthnicity" : "I",
				"valueEthnicity" : "American Indian or Alaska Native"
			}, {
				"idEthnicity" : "A",
				"valueEthnicity" : "Asian"
			}, {
				"idEthnicity" : "B",
				"valueEthnicity" : "Black or African American"
			}, {
				"idEthnicity" : "H",
				"valueEthnicity" : "Hispanic/Latino"
			}, {
				"idEthnicity" : "P",
				"valueEthnicity" : "Native Hawaiian or Other Pacific Islander"
			}, {
				"idEthnicity" : "M",
				"valueEthnicity" : "Two or  More Races"
			}
			// ...
			]
		},
		// For Employee Status Combo List
		employeeStatusList : {
			fields : [ 'idStatus', 'valueStatus' ],
			data : [ {
				"idStatus" : "A",
				"valueStatus" : "Active"
			}, {
				"idStatus" : "N",
				"valueStatus" : "Do not use"
			}, {
				"idStatus" : "I",
				"valueStatus" : "Inactive"
			}, {
				"idStatus" : "T",
				"valueStatus" : "Terminated"
			}
			// ...
			]
		},
		// For Employee Corp State Status Combo List
		employeeCorpStatusList : {
			fields : [ 'idStatus', 'valueStatus' ],
			data : [ {
				"idStatus" : "1",
				"valueStatus" : "Active"
			}, {
				"idStatus" : "2",
				"valueStatus" : "Do not use"
			}, {
				"idStatus" : "0",
				"valueStatus" : "Inactive"
			}
			// ...
			]
		},
		// For Employee Corp State Status Combo List
		employeeCorpStateStatusList : {
			fields : [ 'idStatus', 'valueStatus' ],
			data : [ {
				"idStatus" : "ACT",
				"valueStatus" : "Active"
			}, {
				"idStatus" : "SUS",
				"valueStatus" : "Suspended"
			}, {
				"idStatus" : "DIS",
				"valueStatus" : "Dissolved"
			}, {
				"idStatus" : "ETC",
				"valueStatus" : "Inactive"
			}
			// ...
			]
		},
		/* TrustFund store */
		trustFundList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		commentTrustFundList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		/* Garnishments store */
		garnishmentsList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		commentGarnishmentsList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// For Garnishment Type Combo List
		garnishmentTypeList : {
			fields : [ 'garnishType', 'garnishTypeDesc' ],
			data : [ {
				"garnishType" : "IRS_LEVY",
				"garnishTypeDesc" : "IRS Levy"
			}, {
				"garnishType" : "CHILD_SUPPORT",
				"garnishTypeDesc" : "Child Support"
			}, {
				"garnishType" : "BANKRUPTCY",
				"garnishTypeDesc" : "Bankruptcy"
			}, {
				"garnishType" : "STATE",
				"garnishTypeDesc" : "State"
			}, {
				"garnishType" : "OTHER",
				"garnishTypeDesc" : "Other"
			}, {
				"garnishType" : "CREDIT",
				"garnishTypeDesc" : "Credit"
			}, {
				"garnishType" : "OTHER_IRS",
				"garnishTypeDesc" : "OTHER_IRS"
			}, {
				"garnishType" : "OTHER_STATE",
				"garnishTypeDesc" : "OTHER_STATE"
			}, {
				"garnishType" : "SPOUSAL_SUPPORT",
				"garnishTypeDesc" : "Spousal Support"
			}
			// ...
			]
		},
		// For Garnishment Inactive Reason Combo List
		garnishmentInactiveReasonList : {
			fields : [ 'inactive', 'inactiveDescription' ],
			data : [ {
				"inactive" : "TEMPORARY",
				"inactiveDescription" : "Temporarily Suspended"
			}, {
				"inactive" : "COMPLETED",
				"inactiveDescription" : "Completed"
			}, {
				"inactive" : "CANCELLED",
				"inactiveDescription" : "Cancelled"
			}, {
				"inactive" : "BANKRUPTCY",
				"inactiveDescription" : "Bankruptcy Order received"
			}
			// ...
			]
		},
		// For Garnishment Pay Cycle Combo List
		garnishmentPayCycleList : {
			fields : [ 'idPay', 'valuePay' ],
			data : [ {
				"idPay" : "D",
				"valuePay" : "Daily"
			}, {
				"idPay" : "W",
				"valuePay" : "Weekly"
			}, {
				"idPay" : "BW",
				"valuePay" : "Biweekly"
			}, {
				"idPay" : "SW",
				"valuePay" : "Semi-Monthly"
			}, {
				"idPay" : "M",
				"valuePay" : "Monthly"
			}, {
				"idPay" : "Q",
				"valuePay" : "Quarterly"
			}, {
				"idPay" : "SA",
				"valuePay" : "Semi-Annual"
			}, {
				"idPay" : "A",
				"valuePay" : "Annual"
			}
			// ...
			]
		},
		// For Filing Status Combo List
		filingStatusList : {
			fields : [ 'filingStatus', 'filingStatusDesc' ],
			data : [ {
				"filingStatus" : "1",
				"filingStatusDesc" : "Single"
			}, {
				"filingStatus" : "2",
				"filingStatusDesc" : "Married"
			}, {
				"filingStatus" : "3",
				"filingStatusDesc" : "Married Use Single Rate"
			}, {
				"filingStatus" : "4",
				"filingStatusDesc" : "Non-resident Alien"
			}
			// ...
			]
		},
		// Deduction Store Declaration
		deductionList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		deductionCommentList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// For Inactive Reason Combo List
		deductionInactiveReasonList : {
			fields : [ 'inactive', 'inactiveDescription' ],
			data : [ {
				"inactive" : "AWAITING",
				"inactiveDescription" : "Awaiting Approval"
			}, {
				"inactive" : "TEMPORARY",
				"inactiveDescription" : "Temporarily Disabled"
			}, {
				"inactive" : "CANCELLED",
				"inactiveDescription" : "Cancelled"
			}, {
				"inactive" : "FULLYRECOUPED",
				"inactiveDescription" : "Fully Recouped"
			}
			// ...
			]
		},
		// for When to deduct Combo list
		deductionWhentoDeductList : {
			fields : [ 'whentoDeduct', 'whentoDeductDesc' ],
			data : [ {
				"whentoDeduct" : "PC",
				"whentoDeductDesc" : "Per Pay Check"
			}, {
				"whentoDeduct" : "AP",
				"whentoDeductDesc" : "Per Work Period"
			}
			// ...
			]
		},
		// for Calculate On Combo list
		deductionCalcOnList : {
			fields : [ 'calcOnValue', 'calcOnDescription' ],
			data : [ {
				"calcOnValue" : "G",
				"calcOnDescription" : "Gross"
			}, {
				"calcOnValue" : "TG",
				"calcOnDescription" : "Taxable Gross"
			}, {
				"calcOnValue" : "PG",
				"calcOnDescription" : "Pensionable Gross"
			}, {
				"calcOnValue" : "SG",
				"calcOnDescription" : "Scale Gross"
			}, {
				"calcOnValue" : "STG",
				"calcOnDescription" : "Straight Time Gross"
			}, {
				"calcOnValue" : "STH",
				"calcOnDescription" : "Straight Time Hours"
			}, {
				"calcOnValue" : "H",
				"calcOnDescription" : "Hours"
			}, {
				"calcOnValue" : "D",
				"calcOnDescription" : "Day"
			}, {
				"calcOnValue" : "F",
				"calcOnDescription" : "Flat"
			}
			// ...
			]
		},
		// for Calc By Combo list
		deductionCalcByList : {
			fields : [ 'calcByValue', 'calcByDescription' ],
			data : [ {
				"calcByValue" : "P",
				"calcByDescription" : "Percentage"
			}, {
				"calcByValue" : "F",
				"calcByDescription" : "Flat"
			}
			// ...
			]
		},

		/* Direct Deposit store */
		directDepositList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		commentDirectDepositList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for Account type Combo list
		accountTypeList : {
			fields : [ 'accType', 'accTypeDesc' ],
			data : [ {
				"accType" : "C",
				"accTypeDesc" : "CHECKIND"
			}, {
				"accType" : "S",
				"accTypeDesc" : "SAVINGS"
			}
			// ...
			]
		},

		/* clients store declaration */
		clientsList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'eorEmployeeController/getClientsList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for Employee Search Combo
		empSearchComboList : {
			fields : [ 'empSearch', 'empSearchParam' ],
			data : [ {
				"empSearch" : "idEmployee",
				"empSearchParam" : "Employee#"
			}, {
				"empSearch" : "SSN",
				"empSearchParam" : "SSN#"
			}, {
				"empSearch" : "SSN4LastName",
				"empSearchParam" : "Last 4 of SSN# + Last Name"
			}, {
				"empSearch" : "Names",
				"empSearchParam" : "Last Name, First Name"
			}, {
				"empSearch" : "Phone",
				"empSearchParam" : "Phone"
			}, {
				"empSearch" : "Corp",
				"empSearchParam" : "Corporation name"
			}, {
				"empSearch" : "CorpFedId",
				"empSearchParam" : "Corporation Federal ID"
			}
			// ...
			]
		}
	/* declaration end */
	}
});