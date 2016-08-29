Ext.define('CapsPay.view.adminview.setup.contractunionscheduleoccupationscale.ContractScaleRateImportStore', {
	extend : 'Gearbox.data.file.Store',
	fields : [{
		name : 'contractUnionScheduleOccupationScaleId',
		type : 'int',
		mapping : {
			source : 'Scale Rate Id'
		}
	}, {
		name : 'contractUnionScheduleOccupationId',
		type : 'int',
		mapping : {
			source : 'Schedule Occupation Id'
		}
	}, {
		name : 'contractName',
		type : 'string',
		mapping : {
			source : 'Contract Name'
		},
		mandatory : true
	}, {
		name : 'unionId',
		type : 'string',
		mapping : {
			source : 'Union Id'
		},
		mandatory : true
	}, {
		name : 'scheduleCode',
		type : 'string',
		mapping : {
			source : 'Schedule Code'
		},
		mandatory : true
	}, {
		name : 'occCode',
		type : 'string',
		mapping : {
			source : 'Occ Code'
		},
		mandatory : true
	}, {
		name : 'prod',
		type : 'string',
		mapping : {
			source : 'Prod'
		},
		mandatory : true
	}, {
		name : 'effectiveDate',
		type : 'string',
		mapping : {
			source : 'Effective Date'
		},
		mandatory : true
	}, {
		name : 'scaleRate',
		type : 'float',
		mapping : {
			source : 'Scale Rate'
		},
		mandatory : true
	}, {
		name : 'distantScaleRate',
		type : 'float',
		mapping : {
			source : 'Distant Scale Rate'
		},
		mandatory : true
	}, {
		name : 'rateUnits',
		type : 'string',
		mapping : {
			source : 'Rate Units'
		},
		mandatory : true
	}, {
		name : 'hourlyScaleRate',
		type : 'float',
		mapping : {
			source : 'Hourly Scale Rate'
		},
		mandatory : true
	}, {
		name : 'distantHourlyScaleRate',
		type : 'float',
		mapping : {
			source : 'Distant Hourly Scale Rate'
		},
		mandatory : true
	}, {
		name : 'hourlyScaleOtRate',
		type : 'float',
		mapping : {
			source : 'Hourly Scale OT Rate'
		},
		mandatory : true
	}, {
		name : 'distantHourlyScaleOtRate',
		type : 'float',
		mapping : {
			source : 'Distant Hourly Scale OT Rate'
		},
		mandatory : true
	}, {
		name : 'scaleProdFee',
		type : 'float',
		mapping : {
			source : 'Scale Prod Fee'
		},
		mandatory : true
	}, {
		name : 'scaleProdFeeUnits',
		type : 'string',
		mapping : {
			source : 'Scale Prod Fee Units'
		},
		mandatory : true
	}, {
		name : 'distantScaleProdFee',
		type : 'float',
		mapping : {
			source : 'Distant Scale Prod Fee'
		},
		mandatory : true
	}, {
		name : 'benefitHourlyScaleRate',
		type : 'float',
		mapping : {
			source : 'Benefit Hourly Scale Rate'
		},
		mandatory : true
	}/*, {
		name : 'contractType',
		type : 'string',
		mapping : {
			source : 'Contract Type'
		},
		mandatory : true
	}*/],
	autoGuessMapping : false,
	proxy : {
		type : 'file',
		reader : {
			type : 'file.xlsx'
		},
		writer : 'file.xlsx'
	}
});