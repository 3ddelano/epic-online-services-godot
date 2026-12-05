import re

SINGULAR_ENDINGS = (("sses", "ss"), ("xes", "x"), ("ches", "ch"), ("shes", "sh"), ("ies", "y"))
UNCOUNTABLE_ENDINGS = ("ss", "us", "is", "Data", "data", "Info", "info")
ACRONYM = re.compile(r"[A-Z]{3,}(?=[A-Z][a-z]|[^A-Za-z]|$)")


def snake(name):
    name = re.sub(r"^b(?=[A-Z])", "", name)
    name = re.sub(r"(?<=[A-Z]{2})s(?=[A-Z]|$)", "S", name)
    name = re.sub(r"([A-Z]+)([A-Z][a-z])", r"\1_\2", name)
    name = re.sub(r"([a-z0-9])([A-Z])", r"\1_\2", name)
    return name.lower()


def singular(name):
    for ending, replacement in SINGULAR_ENDINGS:
        if name.endswith(ending):
            return name[:-len(ending)] + replacement
    if name.endswith(UNCOUNTABLE_ENDINGS):
        return name
    return name[:-1] if name.endswith("s") else name


def plural(name):
    return name if name.endswith("s") else name + "s"


def epic_slug(name):
    words = []
    for part in name.split("_"):
        part = re.sub(r"([A-Z]+)([A-Z][a-z])", r"\1-\2", part)
        part = re.sub(r"([a-z])([A-Z])", r"\1-\2", part)
        part = re.sub(r"(?<=[A-Za-z])(?=\d)|(?<=\d)(?=[A-Za-z])", "-", part)
        words.append(part.lower())
    return "-".join(w for w in words if w)


def enum_name(c_type):
    return re.sub(r"^(?:[A-Za-z0-9]+_)?E(?=[A-Z])", "", c_type.removeprefix("EOS_"))


def lower_first(name):
    return name[:1].lower() + name[1:]


def dotnet(name):
    return ACRONYM.sub(lambda m: m.group(0).capitalize(), name)


def wrapper_name(wrapper):
    return dotnet(wrapper.removeprefix("EOSG"))
