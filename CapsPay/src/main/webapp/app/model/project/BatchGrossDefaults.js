Ext.define('CapsPay.model.project.BatchGrossDefaults', {
    extend: 'Ext.data.Model',
    fields : [{
        name : 'batchGrossDefaultId',
        type : 'int',
    },{
        name : 'batchId',
        type : 'int',
    },{
        name : 'startDate',
        type : 'string',
    },{
        name : 'endDate',
        type : 'string',
    },{
        name : 'workStartDate',
        type : 'string',
    },{
        name : 'workEndDate',
        type : 'string',
    },{
        name : 'paymentTypeId',
        type : 'auto',
    },{
        name : 'payUnits1',
        defaultValue : 0.00,
        type : 'float',
    },{
        name : 'payUnits2',
        defaultValue : 0.00,
        type : 'float',
    },{
        name : 'payUnits3',
        defaultValue : 0.00,
        type : 'float',
    },{
        name : 'payUnits4',
        type : 'float',
    },{
        name : 'payUnits5',
        defaultValue : 0.00,
        type : 'float',
    },{
        name : 'payUnits6',
        defaultValue : 0.00,
        type : 'float',
    },{
        name: 'payUnits7',
        defaultValue : 0.00,
        type: 'float',
    },{
        name: 'payUnits8',
        defaultValue : 0.00,
        type: 'float',
    },{
        name: 'payUnits9',
        defaultValue : 0.00,
        type: 'float',
    },{
        name: 'payUnits10',
        defaultValue : 0.00,
        type: 'float',
    },{
        name: 'payTypeDescription1',
        type: 'string',
    },{
        name: 'payTypeDescription2',
        type: 'string',
    },{
        name: 'payTypeDescription3',
        type: 'string',
    },{
        name: 'payTypeDescription4',
        type: 'string',
    },{
        name: 'payTypeDescription5',
        type: 'string',
    },{
        name: 'payTypeDescription6',
        type: 'string',
    },{
        name: 'payTypeDescription7',
        type: 'string',
    },{
        name: 'payTypeDescription8',
        type: 'string',
    },{
        name:   'payTypeDescription9',
        type: 'string',
    },{
        name:  'payTypeDescription10',
        type: 'string',
    },{
        name: 'projectLocationId',
        type: 'auto',
    },{
        name: 'locationName',
        type: 'string',
    },{
        name: 'identifier',
        type: 'int'
    },{
        name : 'updateDatetime',
        type : 'date',
        convert : function(v, record) {
            return Ext.util.Format.date(new Date(record.data.updateDatetime), 'Y-m-d H:i:s');
        }
    },{
        name : 'columnIdentifier',
        type : 'int'
    }
    ]

})
