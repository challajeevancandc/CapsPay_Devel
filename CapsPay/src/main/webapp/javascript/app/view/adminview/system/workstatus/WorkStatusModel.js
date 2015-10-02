/**
 * This class is the view model for the W/c Mapping detail view of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.workstatus.WorkStatusModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.system-workstatus-viewmodel',
    requires:['CapsPay.model.system.WorkStatus'],
	stores:{
		systemWorkStatus:{
			 model:'CapsPay.model.system.WorkStatus',
			 autoLoad: false,
			 proxy: {
		            type: 'ajax',
		            url:'workStatusController/getWorkStatusList',
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},
		unionComboListByContractType : {
			model : 'CapsPay.model.setup.Union',
//			fields : [{name : 'unionId'},{name : 'unionLocalId'},{name : 'parentUnion'},{name : 'description'}],
			autoLoad : false,
//			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'unionController/getUnionComboListByContractType',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for Internal Status Code Day type combo
		dayTypeComboList : {
			fields : [ 'dayType', 'dayTypeDescription' ],
			data : [ 
			{
				"dayType" : "CANC",
				"dayTypeDescription" : "CANC     - Cancelled"
			}, {
				"dayType" : "CAOG",
				"dayTypeDescription" : "CAOG     - Canc - Act of God"
			}, {
				"dayType" : "DOWN",
				"dayTypeDescription" : "DOWN     - Down"
			}, {
				"dayType" : "FIT",
				"dayTypeDescription" : "FIT      - Fitting"
			}, {
				"dayType" : "FITNU",
				"dayTypeDescription" : "FITNU    - Fitting Not Used"
			}, {
				"dayType" : "HOA",
				"dayTypeDescription" : "HOA      - Home on Own Accord"
			}, {
				"dayType" : "HOL",
				"dayTypeDescription" : "HOL      - Unworked Holiday"
			}, {
				"dayType" : "HOLD",
				"dayTypeDescription" : "HOLD     - Hold"
			}, {
				"dayType" : "HOLNOPAY",
				"dayTypeDescription" : "HOLNOPAY - Unworked Unpaid Holiday"
			}, {
				"dayType" : "HOLPAY",
				"dayTypeDescription" : "HOLPAY   - Unworked Paid Holiday"
			}, {
				"dayType" : "IDLE",
				"dayTypeDescription" : "IDLE     - Idle Day"
			},
			// {"dayType" : "IDLEPAY",
			// "dayTypeDescription" : "IDLEPAY - Paid Idle Day" },
			{
				"dayType" : "INTV",
				"dayTypeDescription" : "INTV     - Interview"
			},
			// {"dayType" : "MKUPDAY",
			// "dayTypeDescription" : "MKUPDAY - Make up for a missed day" },
			{
				"dayType" : "TRVD",
				"dayTypeDescription" : "TRVD     - Travel"
			}, {
				"dayType" : "WEAP",
				"dayTypeDescription" : "WEAP     - Weather Permitting"
			}, {
				"dayType" : "WMTST",
				"dayTypeDescription" : "WMTST    - Ward/Mkup Test"
			}, {
				"dayType" : "WORK",
				"dayTypeDescription" : "WORK     - Work Day"
			}
			// ...
			]
		}
	}
   
});