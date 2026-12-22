# Opens a tab in the current folder, up to 9 so Alt + number reaches them all
from kittens.tui.handler import result_handler

MAX_TABS = 9


def main(args):
    pass


@result_handler(no_ui=True)
def handle_result(args, answer, target_window_id, boss):
    manager = boss.active_tab_manager
    if manager is None or len(manager.tabs) < MAX_TABS:
        boss.new_tab_with_cwd()
