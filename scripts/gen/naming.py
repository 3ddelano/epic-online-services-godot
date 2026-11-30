import re


def snake(name):
    name = re.sub(r"^b(?=[A-Z])", "", name)
    name = re.sub(r"([A-Z]+)([A-Z][a-z])", r"\1_\2", name)
    name = re.sub(r"([a-z0-9])([A-Z])", r"\1_\2", name)
    return name.lower()


def singular(name):
    if name.endswith("ies"):
        return name[:-3] + "y"
    return name[:-1] if name.endswith("s") else name


def plural(name):
    return name if name.endswith("s") else name + "s"


def lower_first(name):
    return name[:1].lower() + name[1:]
