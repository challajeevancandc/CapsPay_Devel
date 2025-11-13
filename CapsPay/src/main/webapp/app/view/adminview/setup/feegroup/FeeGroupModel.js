Ext.define('CapsPay.view.adminview.setup.feegroup.FeeGroupModel', {
	extend: 'Ext.app.ViewModel',
	alias: 'viewmodel.setup-feegroup-viewmodel',

	stores: {
		setupFeeGroupList: {
			model: 'CapsPay.model.setup.FeeGroup',
			autoLoad: false,
			remoteFilter: false,
			remoteSort: false,
			proxy: {
				type: 'memory',
				reader: {
					type: 'json',
					rootProperty: 'data'
				}
			},
			data: {
				/*data: [
					{
						feeGroupId: 1,
						arrivalStartDate: new Date(2025, 11, 17),
						arrivalEndDate: new Date(2025, 11, 17),
						capAmount: 300.00,
						year: 2025,
						deleted: 0,
						updateCount: 0,
						subscribedFeeTypeNames: 'EO Handling Fee - Standard, EO Rush Processing'
					},
					{
						feeGroupId: 2,
						arrivalStartDate: new Date(2025, 11, 18),
						arrivalEndDate: new Date(2025, 11, 18),
						capAmount: 400.00,
						year: 2025,
						deleted: 0,
						updateCount: 0,
						subscribedFeeTypeNames: 'EO Handling Fee - Standard, EO Rush Processing'
					},
					{
						feeGroupId: 3,
						arrivalStartDate: new Date(2025, 11, 19),
						arrivalEndDate: new Date(2025, 11, 31),
						capAmount: 500.00,
						year: 2025,
						deleted: 0,
						updateCount: 0,
						subscribedFeeTypeNames: 'EO Handling Fee - Standard, EO Rush Processing, EO Late Submission Fee'
					},
					{
						feeGroupId: 4,
						arrivalStartDate: new Date(2025, 0, 1),
						arrivalEndDate: new Date(2025, 2, 31),
						capAmount: 250.00,
						year: 2025,
						deleted: 0,
						updateCount: 0,
						subscribedFeeTypeNames: 'EO Handling Fee - Standard'
					},
					{
						feeGroupId: 5,
						arrivalStartDate: new Date(2025, 3, 1),
						arrivalEndDate: new Date(2025, 5, 30),
						capAmount: 350.00,
						year: 2025,
						deleted: 0,
						updateCount: 0,
						subscribedFeeTypeNames: 'EO Super Rush Processing, EO Holiday Processing Fee'
					},
					{
						feeGroupId: 6,
						arrivalStartDate: new Date(2024, 0, 1),
						arrivalEndDate: new Date(2024, 11, 31),
						capAmount: 450.00,
						year: 2024,
						deleted: 0,
						updateCount: 0,
						subscribedFeeTypeNames: 'EO Weekend Processing Fee'
					}
				]*/
			}
		},

		feeTypeGroupList: {
			model: 'CapsPay.model.setup.FeeTypeGroup',
			autoLoad: false,
			proxy: {
				type: 'memory',
				reader: {
					type: 'json',
					rootProperty: 'data'
				}
			},
			data: {
				/*data: [
					{ feeTypeGroupId: 1, feeTypeId: 101, feeType: 'EOHF-STD', description: 'EO Handling Fee - Standard', deleted: 0 },
					{ feeTypeGroupId: 2, feeTypeId: 102, feeType: 'EOHF-RUSH', description: 'EO Rush Processing', deleted: 0 },
					{ feeTypeGroupId: 3, feeTypeId: 103, feeType: 'EOHF-LATE', description: 'EO Late Submission Fee', deleted: 0 },
					{ feeTypeGroupId: 4, feeTypeId: 107, feeType: 'EOHF-URGENT', description: 'EO Urgent Processing Fee', deleted: 0 },
					{ feeTypeGroupId: 5, feeTypeId: 108, feeType: 'EOHF-INTL', description: 'EO International Processing Fee', deleted: 0 }
				]*/
			}
		},

		availableFeeTypes: {
			model: 'CapsPay.model.setup.FeeType',
			autoLoad: false,
			proxy: {
				type: 'memory',
				reader: {
					type: 'json',
					rootProperty: 'data'
				}
			},
			data: {
				/*data: [
					{ feeTypeId: 104, feeType: 'EOHF-SUPER', description: 'EO Super Rush Processing', deleted: 0 },
					{ feeTypeId: 105, feeType: 'EOHF-HOLIDAY', description: 'EO Holiday Processing Fee', deleted: 0 },
					{ feeTypeId: 106, feeType: 'EOHF-WEEKEND', description: 'EO Weekend Processing Fee', deleted: 0 },
					{ feeTypeId: 109, feeType: 'EOHF-OVERNIGHT', description: 'EO Overnight Processing Fee', deleted: 0 },
					{ feeTypeId: 110, feeType: 'EOHF-EXPRESS', description: 'EO Express Handling Fee', deleted: 0 },
					{ feeTypeId: 111, feeType: 'EOHF-PREMIUM', description: 'EO Premium Service Fee', deleted: 0 },
					{ feeTypeId: 112, feeType: 'EOHF-BASIC', description: 'EO Basic Processing Fee', deleted: 0 },
					{ feeTypeId: 113, feeType: 'EOHF-ADMIN', description: 'EO Administrative Fee', deleted: 0 },
					{ feeTypeId: 114, feeType: 'EOHF-DOC', description: 'EO Documentation Fee', deleted: 0 },
					{ feeTypeId: 115, feeType: 'EOHF-REVIEW', description: 'EO Review and Verification Fee', deleted: 0 }
				]*/
			}
		},

        //TODO
        //Endpoint available years
		yearComboList: {
			fields: ['year', 'displayYear'],
			autoLoad: true,
			proxy: {
				type: 'memory',
				reader: {
					type: 'json'
				}
			},
			data: [
				{ year: 2024, displayYear: '2024' },
				{ year: 2025, displayYear: '2025' },
				{ year: 2026, displayYear: '2026' }
			]
		}
	}
});
