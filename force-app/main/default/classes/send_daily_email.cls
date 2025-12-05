global class send_daily_email Implements Schedulable
            {
                        global void execute(SchedulableContext sc)
                        {
                           check_rectify_ddestruction_gap.check_ddestruction();
                        }
}