// SPDX-License-Identifier: AGPL-3.0-only
//
//  LogTextView.h
//  GestaltMoon
//
//  Small logging shim for the Cyanide-derived Terminus engine. The engine only
//  needs the log entry points; GestaltMoon keeps its own Swift logging UI.

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

void log_init(void);
void log_write(const char *msg);
void log_write_raw_no_timestamp(const char *msg);
void log_set_verbose(BOOL enabled);
BOOL log_verbose_enabled(void);
void log_user(const char *fmt, ...) __attribute__((format(printf, 1, 2)));
void log_session_begin(void);
void log_session_end(void);
void log_session_flush(void);
void log_session_run_finished(void);
BOOL log_session_critical_begin(void);
void log_session_critical_end(BOOL switched);
void log_live_flush(void);
void log_set_rc_filter(BOOL hideRoutineRemoteCall);
