Ext.define('CapsPay.model.rules.VacationAccrual', {
    extend: 'Ext.data.Model',
    fields: [{
        name: 'vacationAccrualId',
        type: 'int'
    }, {
        name: 'clientId',
        type: 'int'
    },{
        name: 'waitPeriod',
        type: 'int'
    },{
        name: 'band1Duration',
        type: 'int'
    },{
        name: 'band1AccrualHours',
        type: 'int'
    },{
       name: 'band1MaxAccrualHours',
        type: 'int'
    }, {
        name: 'band1AccrualRate',
        type: 'float'
    },{
        name: 'band2Duration',
        type: 'int'
    },{
        name: 'band2AccrualHours',
        type: 'int'
    },{
        name: 'band2MaxAccrualHours',
        type: 'int'
    },{
        name: 'band2AccrualRate',
        type: 'float'
    }, {
        name: 'band3Duration',
        type: 'int'
    },{
        name: 'band3AccrualHours',
        type: 'int'
    },{
        name: 'band3MaxAccrualHours',
        type: 'int'
    },{
        name: 'band3AccrualRate',
        type: 'float'
    }, {
        name: 'band4Duration',
        type: 'int'
    },{
        name: 'band4AccrualHours',
        type: 'int'
    },{
        name: 'band4MaxAccrualHours',
        type: 'int'
    },{
       name: 'band4AccrualRate',
        type: 'float'
    }, {
        name: 'isActive',
        type: 'int'
        }, {
        name: 'isDeleted',
        type: 'int'
    },{
        name: 'updatedBy',
        type: 'int'
    },{
        name: 'updateCount',
        type: 'int'
    },{
        name: 'baseHourPerYear',
        type: 'int'
    }, {
        name : 'updateDatetime',
        type : 'date',
        convert : function(v, record) {
            return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
        }
    },{
            name : 'updateUser',
            type : 'string'
    },{
        name :'band1OverrideAccrualRate',
        type : 'float'
    },{
        name :'band2OverrideAccrualRate',
        type : 'float'
    },{
        name :'band3OverrideAccrualRate',
        type : 'float'
    },{
        name :'band4OverrideAccrualRate',
        type : 'float'
    },{
        name :'isOverride',
        type : 'int'
    },{
        name: 'band5Duration',
        type: 'int'
    },{
        name: 'band5AccrualHours',
        type: 'int'
    },{
        name: 'band5MaxAccrualHours',
        type: 'int'
    },{
        name: 'band5AccrualRate',
        type: 'float'
    },{
        name :'band5OverrideAccrualRate',
        type : 'float'
    }
    ]
});