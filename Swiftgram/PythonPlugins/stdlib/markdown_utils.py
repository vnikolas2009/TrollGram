"""exteraGram SDK: `markdown_utils`, plain-text version.

TrollGram for iOS sends plugin messages as plain text, so the markers are removed and no
entities are produced. Links keep their address: `[name](url)` becomes `name (url)`.
"""

import re


class ParsedMessage:
    def __init__(self, text, entities=()):
        self.text = text
        self.message = text
        self.entities = list(entities)


def parse_markdown(markdown):
    text = re.sub(r"\[([^\]\n]+)\]\(([^)\s]+)\)", r"\1 (\2)", str(markdown))
    text = re.sub(r"```(?:\w+\n)?(.*?)```", r"\1", text, flags=re.S)
    text = re.sub(r"(\*\*|__|~~|\|\||`)(.+?)\1", r"\2", text, flags=re.S)
    return ParsedMessage(text)
