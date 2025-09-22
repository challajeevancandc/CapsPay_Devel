Ext.define('CapsPay.view.mainview.tax.mastertaxQuarterly.MastertaxModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.tax-mastertaxQuarterly-viewmodel',
	requires : ['CapsPay.model.tax.Mastertax'],
	stores : {
		stateComboList : {
			fields : ['state'],
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'masterTaxReportController/getSymmetryStateList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		yearStore : {
			fields : [{
				name : 'year'
			}],
			autoLoad : true,
			data: (function() {
				var y = new Date().getFullYear();
				return [
					{ year: y + 1 },
					{ year: y },
					{ year: y - 1 },
					{ year: y - 2 }
				];
			})()
		},

		eorTypeList : {
			fields : ['eorType', 'eorTypeDesc'],
			data : [{
				"eorType" : "1",
				"eorTypeDesc" : "CAPSLLC"
			}, {
				"eorType" : "2",
				"eorTypeDesc" : "PALLC"
			}, {
				"eorType" : "3",
				"eorTypeDesc" : "CAPSLLC2"
			}, {
				"eorType" : "4",
				"eorTypeDesc" : "CAPSLLC3"
			}]
		},

		arrivalMethodComboList : {
			fields : ['arrivalMethodId', 'arrivalMethod', 'isActive'],
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'batchController/getArrivalMethodComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});